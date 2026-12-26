//! Canonical text hash shared by source intake, source checks and review context.
use sha2::{Digest, Sha256};

pub(crate) fn digest(body: &str) -> String {
    format!(
        "{:x}",
        Sha256::digest(body.replace("\r\n", "\n").trim().as_bytes())
    )
}
