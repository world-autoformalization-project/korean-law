//! The repository owns the reviewer allowlist. A worksheet never supplies its own key.
use super::check;
use crate::{strict_json, text, V};
use anyhow::{ensure, Context, Result};
use serde_json::json;
use std::{
    collections::{BTreeMap, BTreeSet},
    fs,
    io::Write,
    path::Path,
    process::{Command, Stdio},
};

const ALLOWED: &str = "reviews/allowed_signers";

fn reviewers(dir: &Path) -> Result<BTreeSet<String>> {
    let mut ids = BTreeSet::new();
    let mut keys = BTreeSet::new();
    let data = fs::read_to_string(dir.join(ALLOWED))?;
    for line in data
        .lines()
        .filter(|line| !line.trim().is_empty() && !line.starts_with('#'))
    {
        let parts = line.split_ascii_whitespace().collect::<Vec<_>>();
        ensure!(
            parts.len() == 3
                && parts[1] == "ssh-ed25519"
                && parts[0]
                    .bytes()
                    .all(|b| b.is_ascii_alphanumeric() || b"._@-".contains(&b))
                && parts[2]
                    .bytes()
                    .all(|b| b.is_ascii_alphanumeric() || b"+/=".contains(&b)),
            "expected one literal reviewer ID and Ed25519 public key per line"
        );
        ensure!(
            ids.insert(parts[0].to_owned()) && keys.insert(parts[2]),
            "duplicate reviewer or key"
        );
    }
    Ok(ids)
}

fn verify(dir: &Path, reviewer: &str, signature: &str, body: &str) -> Result<()> {
    let mut child = Command::new("ssh-keygen")
        .current_dir(dir)
        .args([
            "-q",
            "-Y",
            "verify",
            "-f",
            ALLOWED,
            "-I",
            reviewer,
            "-n",
            "lexkernel-review",
            "-s",
            signature,
        ])
        .stdin(Stdio::piped())
        .stdout(Stdio::null())
        .spawn()
        .context("OpenSSH ssh-keygen is required to check legal review signatures")?;
    let input = child
        .stdin
        .take()
        .context("verification stdin")?
        .write_all(body.as_bytes());
    ensure!(child.wait()?.success(), "invalid review signature");
    input?;
    Ok(())
}

struct Record {
    status: &'static str,
    annotation: V,
}

pub struct Ledger(BTreeMap<String, Record>);

pub fn load(dir: &Path, sheets: &BTreeMap<String, V>) -> Result<Ledger> {
    let reviewers = reviewers(dir)?;
    let mut files = BTreeSet::new();
    for entry in fs::read_dir(dir.join("reviews"))? {
        let entry = entry?;
        ensure!(
            entry.file_type()?.is_file(),
            "unexpected review directory or symlink"
        );
        files.insert(
            entry
                .file_name()
                .into_string()
                .map_err(|_| anyhow::anyhow!("invalid review filename"))?,
        );
    }
    files.remove("allowed_signers");
    files.remove(".gitattributes");
    let mut records = BTreeMap::new();
    for (id, sheet) in sheets {
        let name = format!("{id}.json");
        if !files.remove(&name) {
            continue;
        }
        let signature = format!("{name}.sig");
        ensure!(files.remove(&signature), "missing signature for {id}");
        let body = fs::read_to_string(dir.join("reviews").join(&name))?;
        ensure!(
            !body.contains('\r'),
            "review must use LF before signing: {id}"
        );
        let submitted = strict_json::parse(&body).with_context(|| name.clone())?;
        let current = check(sheet, &submitted, true).with_context(|| name.clone())?;
        let annotation = &submitted["annotation"];
        let reviewer = text(&annotation["reviewer"])?;
        ensure!(reviewers.contains(reviewer), "untrusted reviewer for {id}");
        verify(dir, reviewer, &format!("reviews/{signature}"), &body)
            .with_context(|| name.clone())?;
        let status = if !current {
            "stale"
        } else {
            match text(&annotation["decision"])? {
                "consistent" => "approved",
                "needsChanges" => "needsChanges",
                "uncertain" => "uncertain",
                "withdrawn" => "withdrawn",
                _ => unreachable!(),
            }
        };
        records.insert(
            id.clone(),
            Record {
                status,
                annotation: annotation.clone(),
            },
        );
    }
    ensure!(
        files.is_empty(),
        "unknown, duplicate or orphan review files: {files:?}"
    );
    Ok(Ledger(records))
}

impl Ledger {
    pub fn status(&self, id: &str) -> &'static str {
        self.0.get(id).map_or("pending", |r| r.status)
    }

    pub fn labels(&self) -> BTreeMap<String, &'static str> {
        self.0
            .iter()
            .map(|(id, r)| {
                let label = match r.status {
                    "approved" => "검토 승인",
                    "needsChanges" => "수정 요청",
                    "uncertain" => "판단 보류",
                    "withdrawn" => "검토 철회",
                    _ => "재검토 필요",
                };
                (id.clone(), label)
            })
            .collect()
    }

    pub fn summary(&self, total: usize) -> (&'static str, V) {
        let mut counts = BTreeMap::from([
            ("pending", total - self.0.len()),
            ("approved", 0),
            ("needsChanges", 0),
            ("uncertain", 0),
            ("withdrawn", 0),
            ("stale", 0),
        ]);
        for r in self.0.values() {
            *counts.entry(r.status).or_default() += 1;
        }
        let overall = if total > 0 && counts["approved"] == total {
            "approved"
        } else {
            "pending"
        };
        (overall, json!(counts))
    }

    pub fn queue(&self, sheets: &BTreeMap<String, V>) -> Vec<V> {
        let mut queue = Vec::new();
        for (id, sheet) in sheets {
            let status = self.status(id);
            if status == "approved" {
                continue;
            }
            let focus = &sheet["focus"];
            queue.push(
                json!({"ruleId":id,"module":focus["module"],"statute":focus["source"]["statuteTitle"],"article":focus["rule"]["article"],
                "title":focus["rule"]["title"],"source":focus["source"]["id"],
                "status":status,"lastAnnotation":self.0.get(id).map(|r| &r.annotation),
                "export":format!("node scripts/run.mjs review {id} --export {id}.json")}),
            );
        }
        queue
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    // No registry rules or real reviewers. Test keys never enter the repository trust list.
    #[test]
    fn only_current_signed_reviews_count() -> Result<()> {
        let dir = Path::new("target").join(format!("review-fixture-{}", std::process::id()));
        fs::create_dir(&dir)?;
        let reviews = dir.join("reviews");
        fs::create_dir(&reviews)?;
        let ssh = |args: &[&str]| {
            let result = Command::new("ssh-keygen")
                .current_dir(&dir)
                .args(args)
                .output()
                .unwrap();
            assert!(
                result.status.success(),
                "{}",
                String::from_utf8_lossy(&result.stderr)
            );
        };
        ssh(&["-q", "-t", "ed25519", "-N", "", "-f", "fixture"]);
        let key = fs::read_to_string(dir.join("fixture.pub"))?;
        let key = key.split_whitespace().nth(1).unwrap();
        let trusted = format!("test-only ssh-ed25519 {key}\n");
        let allow = dir.join(ALLOWED);
        fs::write(&allow, &trusted)?;
        let path = reviews.join("sample.json");
        let sig = reviews.join("sample.json.sig");
        let mut draft = json!({"schema":"review/2","focus":{"rule":{"id":"sample"}},"contextSha256":"a".repeat(64),
            "annotation":{"reviewer":"test-only","reviewedOn":"2024-02-29","decision":"consistent",
            "rationale":"test-only rationale","evidence":"test-only citation"}});
        let mut sheets = BTreeMap::from([("sample".into(), draft.clone())]);
        sheets.get_mut("sample").unwrap()["annotation"] = json!({});
        for (key, value) in [
            ("reviewedOn", "2025-02-29"),
            ("reviewedOn", ""),
            ("reviewer", " "),
            ("evidence", ""),
            ("rationale", ""),
            ("decision", "approved"),
        ] {
            let mut incomplete = draft.clone();
            incomplete["annotation"][key] = json!(value);
            assert!(check(&sheets["sample"], &incomplete, true).is_err());
        }
        let check = |sheets: &BTreeMap<String, V>| load(&dir, sheets);
        assert_eq!(check(&sheets)?.summary(1).1["pending"], 1);
        for (decision, status) in [
            ("consistent", "approved"),
            ("uncertain", "uncertain"),
            ("needsChanges", "needsChanges"),
            ("withdrawn", "withdrawn"),
        ] {
            draft["annotation"]["decision"] = json!(decision);
            fs::write(&path, serde_json::to_string_pretty(&draft)?)?;
            assert!(check(&sheets).is_err());
            ssh(&[
                "-Y",
                "sign",
                "-n",
                "lexkernel-review",
                "-f",
                "fixture",
                "reviews/sample.json",
            ]);
            let lf = fs::read_to_string(&path)?;
            fs::write(&path, lf.replace('\n', "\r\n"))?;
            assert!(check(&sheets)
                .err()
                .unwrap()
                .to_string()
                .contains("must use LF"));
            fs::write(&path, lf)?;
            let ledger = check(&sheets)?;
            assert_eq!(ledger.status("sample"), status);
            assert_eq!(ledger.summary(1).0 == "approved", decision == "consistent");
            assert_eq!(ledger.queue(&sheets).is_empty(), decision == "consistent");
            if decision == "consistent" {
                assert_eq!(ledger.summary(2).0, "pending");
                let mut changed = sheets.clone();
                changed.get_mut("sample").unwrap()["contextSha256"] = json!("b".repeat(64));
                let stale = check(&changed)?;
                assert_eq!(stale.queue(&changed)[0]["status"], "stale");
                assert_eq!(stale.summary(1).0, "pending");
                fs::write(
                    &path,
                    draft
                        .to_string()
                        .replacen('{', r#"{"schema":"review/2","#, 1),
                )?;
                assert!(check(&sheets).is_err());
                fs::write(&path, serde_json::to_string_pretty(&draft)?)?;
                fs::write(&allow, trusted.replace("test-only", "*"))?;
                assert!(check(&sheets).is_err());
                fs::write(&allow, trusted.replace("test-only", "other"))?;
                assert!(check(&sheets).is_err());
                fs::write(&allow, &trusted)?;
                fs::write(reviews.join("copy.json"), draft.to_string())?;
                assert!(check(&sheets).is_err());
                fs::remove_file(reviews.join("copy.json"))?;
            }
            let mut forged = draft.clone();
            forged["annotation"]["rationale"] = json!("tampered");
            fs::write(&path, forged.to_string())?;
            assert!(check(&sheets).is_err());
            fs::remove_file(&path)?;
            assert!(check(&sheets).is_err());
            fs::remove_file(&sig)?;
        }
        fs::remove_dir_all(dir)?;
        Ok(())
    }
}
