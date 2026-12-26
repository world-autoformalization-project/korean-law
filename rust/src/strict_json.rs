//! Shared decoder for requests, kernel responses and repository records.
use anyhow::{ensure, Result};
use serde_json::Value;
use std::borrow::Cow;

// Count the root as a container, matching serde_json and Lean's StrictJson.
const MAX_CONTAINERS: usize = 127;

/// serde_json's arbitrary-precision visitor can treat a first field named
/// "$serde_json::private::Number" as a number. Double the initial dollar in
/// *every* dollar-prefixed object key, including escaped dollars. This keeps
/// distinct names distinct and preserves equality after unescaping. String
/// values and number lexemes pass through unchanged.
fn protect_keys(input: &str) -> Result<(Cow<'_, str>, usize)> {
    let (mut quoted, mut escaped, mut count) = (false, false, 0);
    let (mut depth, mut start, mut copied) = (0usize, None, 0);
    let mut protected = String::new();
    for (i, b) in input.bytes().enumerate() {
        match b {
            _ if escaped => escaped = false,
            b'\\' => escaped = true,
            b'"' => {
                quoted = !quoted;
                if quoted {
                    start = Some(i + 1);
                }
            }
            _ if quoted => {}
            b'{' | b'[' => {
                depth += 1;
                ensure!(depth <= MAX_CONTAINERS, "JSON nesting limit exceeded");
            }
            b'}' | b']' => depth = depth.saturating_sub(1),
            b':' => {
                count += 1;
                if let Some(pos) = start.take() {
                    let key = &input[pos..];
                    if key.starts_with('$') || key.starts_with("\\u0024") {
                        protected.push_str(&input[copied..pos]);
                        protected.push('$');
                        copied = pos;
                    }
                }
            }
            _ => {}
        }
    }
    if copied == 0 {
        return Ok((Cow::Borrowed(input), count));
    }
    protected.push_str(&input[copied..]);
    Ok((Cow::Owned(protected), count))
}

/// Every unquoted colon introduces one member in valid JSON. The decoder
/// cannot add members. A smaller count detects any duplicate, even inside
/// nested arrays or when the keys used different escape sequences.
fn restore_fields(value: &mut Value, protected: bool) -> usize {
    match value {
        Value::Object(map) => {
            if protected && map.keys().any(|k| k.starts_with("$$")) {
                for (mut key, child) in std::mem::take(map) {
                    if key.starts_with("$$") {
                        key.remove(0);
                    }
                    map.insert(key, child);
                }
            }
            map.len()
                + map
                    .values_mut()
                    .map(|v| restore_fields(v, protected))
                    .sum::<usize>()
        }
        Value::Array(xs) => xs.iter_mut().map(|v| restore_fields(v, protected)).sum(),
        _ => 0,
    }
}

pub fn parse(input: &str) -> Result<Value> {
    let (text, fields) = protect_keys(input)?;
    let mut value = serde_json::from_str(&text)?;
    ensure!(
        fields == restore_fields(&mut value, matches!(text, Cow::Owned(_))),
        "duplicate JSON field"
    );
    Ok(value)
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn object_fields_survive_both_value_and_text_serialization() {
        let integer = "-1234567890123456789012345678901234567890";
        for key in [
            "$serde_json::private::Number",
            "$serde_json::private::RawValue",
        ] {
            let escaped = key.replace('$', "\\u0024");
            let single = parse(&format!(r#"{{"{key}":"42"}}"#)).unwrap();
            assert_eq!(single[key], "42");
            assert_eq!(parse(&single.to_string()).unwrap(), single);
            let fields = format!(r#""{escaped}":{integer}"#);
            let first = parse(&format!(r#" [{{{fields},"z":true}}] "#)).unwrap();
            let last = parse(&format!(r#"[{{"z":true,{fields}}}]"#)).unwrap();
            assert_eq!(first, last);
            assert_eq!(first[0][key].to_string(), integer);
            let envelope = json!({"case": first});
            assert_eq!(envelope["case"], first);
            assert_eq!(
                parse(&serde_json::to_string(&envelope).unwrap()).unwrap(),
                envelope
            );
            let repeated = format!(r#"[{{"{key}":0,{fields}}}]"#);
            assert_eq!(
                parse(&repeated).unwrap_err().to_string(),
                "duplicate JSON field"
            );
        }
    }

    #[test]
    fn restoration_changes_neither_values_nor_existing_dollars() {
        let ordinary = r#"{
            "a":9007199254740993,"b":340282366920938463463374607431768211456,
            "c":-7.125e+30,"d":1E-12,"e":"$serde_json::private::Number",
            "f":"\"$quoted\": {\"$k\": 2}","g":"\\u0024","h":"$$"
        }"#;
        let expected: Value = serde_json::from_str(ordinary).unwrap();
        let plain = parse(ordinary).unwrap();
        assert_eq!(plain, expected);
        assert_eq!(plain["a"].to_string(), "9007199254740993");
        assert_eq!(
            plain["b"].to_string(),
            "340282366920938463463374607431768211456"
        );
        let fields = r#"{"$":1,"$$":2,"\u0024$$":3,"\\u0024":4,
            "$serde_json::private::Number":5,"$$serde_json::private::Number":6}"#;
        let wrapped = parse(&format!("[{fields},{ordinary}]")).unwrap();
        assert_eq!(wrapped[0], serde_json::from_str::<Value>(fields).unwrap());
        assert_eq!(wrapped[1], expected);
        assert_eq!(parse(&wrapped.to_string()).unwrap(), wrapped);
    }

    #[test]
    fn depth_is_counted_by_container_and_ignores_brackets_in_strings() {
        for (open, close) in [("[", "]"), (r#"{"k":"#, "}")] {
            let nested =
                |depth| format!(r#"{}"[{{[]}}]"{}"#, open.repeat(depth), close.repeat(depth));
            let valid = nested(MAX_CONTAINERS);
            let parsed = parse(&valid).unwrap();
            assert_eq!(parsed.to_string(), valid);
            assert_eq!(
                parse(&nested(MAX_CONTAINERS + 1)).unwrap_err().to_string(),
                "JSON nesting limit exceeded"
            );
        }
    }
}
