//! Composition root. Run from the checkout root.
mod audit;
mod digest;
#[path = "../../src/interpretive/mod.rs"]
mod interpretive;
mod port;
mod projections;
mod protocol;
mod review;
mod strict_json;
#[cfg(test)]
mod tests;
use anyhow::{bail, ensure, Context, Result};
use interpretive::Mode;
use serde_json::{json, Value as V};
use std::{
    io::{self, BufRead, Read, Write},
    process::{Command, Stdio},
};

fn text(v: &V) -> Result<&str> {
    v.as_str().context("expected string")
}
fn array(v: &V) -> Result<&Vec<V>> {
    v.as_array().context("expected array")
}
fn read(path: &str) -> Result<V> {
    strict_json::parse(&std::fs::read_to_string(path).with_context(|| path.to_owned())?)
        .with_context(|| path.to_owned())
}
fn kernel() -> Command {
    Command::new(format!(
        "lean/.lake/build/bin/lexkernel{}",
        std::env::consts::EXE_SUFFIX
    ))
}

fn evaluate(mode: Mode) -> Result<()> {
    let mut child = kernel()
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .spawn()?;
    let mut input = child.stdin.take().context("stdin")?;
    let mut output = io::BufReader::new(child.stdout.take().context("stdout")?).lines();
    for line in io::stdin().lock().lines() {
        let line = line?;
        let mut execute = || -> Result<V> {
            let case = strict_json::parse(&line)?;
            interpretive::evaluate(case, mode, &mut |request| {
                writeln!(input, "{request}")?;
                strict_json::parse(&output.next().context("kernel closed")??)
            })
        };
        println!(
            "{}",
            execute().unwrap_or_else(|err| json!({"error":err.to_string()}))
        );
    }
    drop(input);
    ensure!(child.wait()?.success(), "kernel failed");
    Ok(())
}

fn main() -> Result<()> {
    let args: Vec<_> = std::env::args().skip(1).collect();
    match args
        .iter()
        .map(String::as_str)
        .collect::<Vec<_>>()
        .as_slice()
    {
        ["sync"] | ["check"] | ["review", _] | ["review", _, "--check"] | ["review", _, "--export", _] => {
            let out = kernel().arg("export").output()?;
            ensure!(
                out.status.success(),
                "{}",
                String::from_utf8_lossy(&out.stderr)
            );
            let ir = strict_json::parse(std::str::from_utf8(&out.stdout)?)?;
            let registry = audit::validate(&ir)?;
            if args[0] == "review" {
                let annotation = if args.len() == 3 {
                    let mut raw = String::new();
                    io::stdin().lock().read_to_string(&mut raw)?;
                    Some(strict_json::parse(&raw)?)
                } else {
                    None
                };
                return review::run(
                    &registry,
                    &args[1],
                    annotation,
                    args.get(3).map(String::as_str),
                );
            }
            projections::run(&registry, args[0] == "sync")
        }
        ["compare"] | ["enact"] => {
            let flag = if args[0] == "enact" {
                "--enact"
            } else {
                "--arguments"
            };
            ensure!(kernel().arg(flag).status()?.success(), "kernel failed");
            Ok(())
        }
        ["port-law", rest @ ..] => port::run(rest),
        ["eval"] | ["eval", "--mode", "strict"] => evaluate(Mode::Strict),
        ["eval", "--interpretive"] | ["eval", "--mode", "interpretive"] => evaluate(Mode::Interpretive),
        ["eval", "--explore"] | ["eval", "--mode", "exploratory"] => evaluate(Mode::Exploratory),
        _ => bail!(
            "usage: lexctl review ID [--check | --export FILE] | review --queue | check | sync | compare | enact | eval [--mode strict|interpretive|exploratory | --interpretive | --explore]"
        ),
    }
}
