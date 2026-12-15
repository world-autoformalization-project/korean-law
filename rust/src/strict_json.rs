//! Shared JSON decoder for requests, Lean responses and repository records. On valid JSON every unquoted colon introduces one map
//! entry. Decoding cannot add entries, so a loss anywhere (even inside an
//! array or behind an escaped key) is visible in the total.
use anyhow::{ensure, Result};
use serde_json::Value;

fn raw_fields(input: &str) -> usize {
    let (mut quoted, mut escaped, mut count) = (false, false, 0);
    for b in input.bytes() {
        match b {
            _ if escaped => escaped = false,
            b'\\' => escaped = true,
            b'"' => quoted = !quoted,
            b':' if !quoted => count += 1,
            _ => {}
        }
    }
    count
}

fn decoded_fields(v: &Value) -> usize {
    match v {
        Value::Object(map) => map.len() + map.values().map(decoded_fields).sum::<usize>(),
        Value::Array(xs) => xs.iter().map(decoded_fields).sum(),
        _ => 0,
    }
}

pub fn parse(input: &str) -> Result<Value> {
    let value = serde_json::from_str(input)?;
    ensure!(
        raw_fields(input) == decoded_fields(&value),
        "duplicate JSON field"
    );
    Ok(value)
}
