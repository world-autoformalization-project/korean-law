//! Check every branch exactly once, including short-circuited expressions.
//! Both consumers are exhaustive over this private tree.
use super::{fields, Scalar, Sort};
use crate::{array, text, V};
use anyhow::{bail, ensure, Context, Result};
use std::collections::HashMap;

pub(super) type Symbols<'a> = HashMap<&'a str, (usize, Sort)>;
type Child<'a> = Box<Expr<'a>>;

pub(super) struct Expr<'a> {
    sort: Sort,
    term: Term<'a>,
}

enum Term<'a> {
    Const(Scalar<'a>),
    Variable(&'a str, usize),
    If(Child<'a>, Child<'a>, Child<'a>),
    Not(Child<'a>),
    All(Vec<Expr<'a>>),
    Any(Vec<Expr<'a>>),
    Add(Child<'a>, Child<'a>),
    Compare(Cmp, Child<'a>, Child<'a>),
}
enum Cmp {
    Equal,
    Different,
    Less,
    Greater,
    AtMost,
    AtLeast,
}

impl Cmp {
    fn parse(op: &str, sort: Sort) -> Result<Self> {
        Ok(match op {
            "=" => Self::Equal,
            "#" => Self::Different,
            "<" if sort == Sort::Int => Self::Less,
            ">" if sort == Sort::Int => Self::Greater,
            "<=" if sort == Sort::Int => Self::AtMost,
            ">=" if sort == Sort::Int => Self::AtLeast,
            _ => bail!("invalid comparison {op}"),
        })
    }

    fn test(&self, a: Scalar, b: Scalar) -> Result<bool> {
        Ok(match self {
            Self::Equal => a == b,
            Self::Different => a != b,
            Self::Less => a.number()? < b.number()?,
            Self::Greater => a.number()? > b.number()?,
            Self::AtMost => a.number()? <= b.number()?,
            Self::AtLeast => a.number()? >= b.number()?,
        })
    }
    fn symbol(&self) -> &'static str {
        match self {
            Self::Equal => "=",
            Self::Different => "#",
            Self::Less => "<",
            Self::Greater => ">",
            Self::AtMost => "<=",
            Self::AtLeast => ">=",
        }
    }
}

impl<'a> Expr<'a> {
    pub(super) fn checked(e: &'a V, vars: &Symbols, expected: Sort) -> Result<Self> {
        let expr = Self::parse(e, vars)?;
        ensure!(expr.sort == expected, "incompatible protocol expression");
        Ok(expr)
    }

    fn parse(e: &'a V, vars: &Symbols) -> Result<Self> {
        let child = |k: &str, t| Self::checked(&e[k], vars, t).map(Box::new);
        let op = text(&e["op"])?;
        let (sort, term) = match op {
            "const" => {
                fields(e, &["op", "value"])?;
                let x = Scalar::parse(&e["value"])?;
                (x.sort(), Term::Const(x))
            }
            "var" => {
                fields(e, &["op", "name"])?;
                let name = text(&e["name"])?;
                let &(index, sort) = vars.get(name).context("unknown variable")?;
                (sort, Term::Variable(name, index))
            }
            "if" => {
                fields(e, &["op", "cond", "thenExpr", "elseExpr"])?;
                let a = child("cond", Sort::Bool)?;
                let b = Self::parse(&e["thenExpr"], vars)?;
                let c = child("elseExpr", b.sort)?;
                (b.sort, Term::If(a, Box::new(b), c))
            }
            "not" => {
                fields(e, &["op", "arg"])?;
                (Sort::Bool, Term::Not(child("arg", Sort::Bool)?))
            }
            "and" | "or" => {
                fields(e, &["op", "args"])?;
                let items = array(&e["args"])?
                    .iter()
                    .map(|x| Self::checked(x, vars, Sort::Bool))
                    .collect::<Result<Vec<_>>>()?;
                (
                    Sort::Bool,
                    if op == "and" {
                        Term::All(items)
                    } else {
                        Term::Any(items)
                    },
                )
            }
            "add" => {
                fields(e, &["op", "left", "right"])?;
                (
                    Sort::Int,
                    Term::Add(child("left", Sort::Int)?, child("right", Sort::Int)?),
                )
            }
            "cmp" => {
                fields(e, &["op", "left", "right", "comparator"])?;
                let a = Self::parse(&e["left"], vars)?;
                let b = child("right", a.sort)?;
                let cmp = Cmp::parse(text(&e["comparator"])?, a.sort)?;
                (Sort::Bool, Term::Compare(cmp, Box::new(a), b))
            }
            _ => bail!("unsupported protocol node {op}"),
        };
        Ok(Self { sort, term })
    }

    pub(super) fn holds(&self, state: &[Scalar<'a>]) -> Result<bool> {
        match self.eval(state)? {
            Scalar::Bool(x) => Ok(x),
            _ => bail!("expected a boolean condition"),
        }
    }

    pub(super) fn eval(&self, state: &[Scalar<'a>]) -> Result<Scalar<'a>> {
        Ok(match &self.term {
            Term::Const(x) => *x,
            Term::Variable(_, i) => state[*i],
            Term::If(a, b, c) => if a.holds(state)? { b } else { c }.eval(state)?,
            Term::Not(x) => Scalar::Bool(!x.holds(state)?),
            Term::All(args) => {
                for x in args {
                    if !x.holds(state)? {
                        return Ok(Scalar::Bool(false));
                    }
                }
                Scalar::Bool(true)
            }
            Term::Any(args) => {
                for x in args {
                    if x.holds(state)? {
                        return Ok(Scalar::Bool(true));
                    }
                }
                Scalar::Bool(false)
            }
            Term::Add(a, b) => Scalar::Int(
                a.eval(state)?
                    .number()?
                    .checked_add(b.eval(state)?.number()?)
                    .context("integer overflow")?,
            ),
            Term::Compare(cmp, a, b) => Scalar::Bool(cmp.test(a.eval(state)?, b.eval(state)?)?),
        })
    }

    pub(super) fn tla(&self) -> String {
        let join = |xs: &[Self], symbol: &str, identity| {
            if xs.is_empty() {
                Scalar::Bool(identity).tla()
            } else {
                format!(
                    "({})",
                    xs.iter().map(Self::tla).collect::<Vec<_>>().join(symbol)
                )
            }
        };
        match &self.term {
            Term::Const(x) => x.tla(),
            Term::Variable(name, _) => (*name).to_owned(),
            Term::If(c, t, f) => format!("(IF {} THEN {} ELSE {})", c.tla(), t.tla(), f.tla()),
            Term::Not(x) => format!("(~{})", x.tla()),
            Term::All(xs) => join(xs, " /\\ ", true),
            Term::Any(xs) => join(xs, " \\/ ", false),
            Term::Add(a, b) => format!("({} + {})", a.tla(), b.tla()),
            Term::Compare(op, a, b) => format!("({} {} {})", a.tla(), op.symbol(), b.tla()),
        }
    }
}
