//! Source intake is explicit. Updating a record does not approve changes to Lean anchors.
use crate::{read, text, V};
use anyhow::{bail, ensure, Context, Result};
use sha2::{Digest, Sha256};
use std::{fs, path::Path};

pub fn digest(body: &str) -> String {
    format!(
        "{:x}",
        Sha256::digest(body.replace("\r\n", "\n").trim().as_bytes())
    )
}

struct LockUpdate {
    contents: String,
    messages: Vec<String>,
}

fn pending_lock(path: &Path) -> Result<Option<LockUpdate>> {
    let mut rows = read(path.to_str().context("source path")?)?;
    let mut messages = Vec::new();
    for row in rows.as_array_mut().context("source array")? {
        let body = text(&row["verbatimText"])?;
        ensure!(!body.trim().is_empty(), "empty source");
        let sha = digest(body);
        if row["verbatimHash"] != sha {
            messages.push(format!("{} {} {}", path.display(), row["id"], sha));
            row["verbatimHash"] = V::String(sha);
        }
    }
    if messages.is_empty() {
        Ok(None)
    } else {
        Ok(Some(LockUpdate {
            contents: serde_json::to_string_pretty(&rows)? + "\n",
            messages,
        }))
    }
}

pub fn run(args: &[&str]) -> Result<()> {
    if args == ["--lock-all"] {
        // Validate all records before updating any lock. A malformed file must
        // not leave earlier records locked against a partially read source set.
        let mut pending = Vec::new();
        for tier in ["statutes", "decrees", "constitution", "ministerial_rules"] {
            let root = Path::new("src/laws").join(tier);
            if root.exists() {
                for dir in fs::read_dir(root)? {
                    let file = dir?.path().join("source_texts.json");
                    if file.is_file() {
                        if let Some(contents) = pending_lock(&file)? {
                            pending.push((file, contents));
                        }
                    }
                }
            }
        }
        for (file, update) in pending {
            fs::write(file, update.contents)?;
            for message in update.messages {
                println!("{message}");
            }
        }
        return Ok(());
    }
    let arg = |name: &str| {
        args.windows(2)
            .find(|v| v[0] == name)
            .map(|v| v[1])
            .with_context(|| format!("missing {name}"))
    };
    let tier = arg("--tier")?;
    let module = match tier {
        "statutes" => "Statutes",
        "decrees" => "Decrees",
        "constitution" => "Constitution",
        "ministerial_rules" => "MinisterialRules",
        _ => bail!("invalid tier"),
    };
    let slug = arg("--id")?;
    ensure!(
        slug.split('_')
            .all(|s| s.starts_with(|c: char| c.is_ascii_lowercase())
                && s.chars()
                    .all(|c| c.is_ascii_lowercase() || c.is_ascii_digit())),
        "invalid slug"
    );
    let name = slug
        .split('_')
        .map(|s| s[..1].to_ascii_uppercase() + &s[1..])
        .collect::<String>();
    let id = arg("--statute-id")?;
    let title = arg("--title")?;
    let regime = arg("--regime").unwrap_or("civilFlexible");
    ensure!(
        matches!(
            regime,
            "literalOnly"
                | "criminalStrict"
                | "taxStrict"
                | "civilFlexible"
                | "protectiveTeleological"
        ),
        "invalid regime"
    );
    ensure!(
        !id.is_empty()
            && !title.is_empty()
            && [id, title]
                .iter()
                .all(|s| !s.contains(['"', '\\', '\n', '\r'])),
        "invalid metadata"
    );
    let source = format!("src/laws/{tier}/{slug}/source_texts.json");
    let lean = format!("lean/LexKernel/Laws/{module}/{name}.lean");
    let vectors = format!("tests/vectors/{slug}.json");
    for path in [&source, &lean, &vectors] {
        ensure!(!Path::new(path).exists(), "{path} exists");
    }
    let ns = format!("LexKernel.Laws.{module}.{name}");
    let data=format!("import LexKernel.NormativeIR.Rule\n\nnamespace {ns}\n\ndef defaultRegime : InterpretationRegime := .{regime}\n\ndef statute : StatutePackage where\n  lawPath := \"{tier}/{slug}\"\n  title := \"{title}\"\n  statuteId := \"{id}\"\n  rules := []\n\nend {ns}\n");
    for (file, content) in [(source, "[]\n"), (vectors, "[]\n"), (lean, data.as_str())] {
        fs::create_dir_all(Path::new(&file).parent().unwrap())?;
        fs::write(file, content)?;
    }
    println!("Complete sources, rule regime, vectors and trace, then import {ns} and register {module}.{name}.statute");
    Ok(())
}
