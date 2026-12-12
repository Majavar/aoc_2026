use scan_fmt::scan_fmt;
use std::{cmp::Ordering, env::args, fs::read_to_string, iter, ops::Index, str::FromStr};

fn greatest_common_divisor(mut a: i32, mut b: i32) -> i32 {
    if a == 0 { return b };
    if b == 0 { return a };

    while b != 0 {
        let t = b;

        b = a % b;
        a = t;
    }

    a
}

#[derive(Debug, Clone)]
pub enum Rule {
    Absolute(i32, i32),
    Between(String, String),
    Relative(String, i32, i32),
}

impl Rule {
    fn locations(&self) -> Vec<&str> {
        match &self {
            Rule::Absolute(_, _) => vec![],
            Rule::Between(l, r) => vec![&l, &r],
            Rule::Relative(r, _, _) => vec![&r],
        }
    }
}

#[derive(Debug, Clone)]
pub struct Entry(String, Rule);

impl FromStr for Entry {
    type Err = ();

    fn from_str(s: &str) -> Result<Self, Self::Err> {
        if let Ok((location, x, y)) = scan_fmt!(s, "{} is at {d},{d}", String, i32, i32) {
            Ok(Entry(location, Rule::Absolute(x, y)))
        } else if let Ok((location, left, right)) =
            scan_fmt!(s, "{} is between {} and {}", String, String, String)
        {
            Ok(Entry(location, Rule::Between(left, right)))
        } else if let Ok((location, dx, dy, from_)) =
            scan_fmt!(s, "{} is {},{} from {}", String, i32, i32, String)
        {
            Ok(Entry(location, Rule::Relative(from_, dx, dy)))
        } else {
            Err(())
        }
    }
}

#[derive(Debug)]
pub struct Expression {
    values: Vec<i32>,
    result: [i32; 2],
}

impl Index<usize> for Expression {
    type Output = i32;

    fn index(&self, index: usize) -> &Self::Output {
        &self.values[index]
    }
}

impl Expression {
    pub fn from_rule(r: &Entry, variables: &[&str]) -> Self {
        let len = variables.len();
        let mut values = vec![0; len];
        let idx = |s: &str| variables.iter().position(|&x| x == s).unwrap();
        match (&r.0, &r.1) {
            (loc, Rule::Absolute(x, y)) => {
                values[idx(loc.as_str())] = 1;
                Expression {
                    values,
                    result: [*x, *y],
                }
            }
            (loc, Rule::Between(l, r)) => {
                values[idx(loc.as_str())] = 2;
                values[idx(l.as_str())] = -1;
                values[idx(r.as_str())] = -1;
                Expression {
                    values,
                    result: [0, 0],
                }
            }
            (loc, Rule::Relative(r, x, y)) => {
                values[idx(loc.as_str())] = 1;
                values[idx(r.as_str())] = -1;
                Expression {
                    values,
                    result: [*x, *y],
                }
            }
        }
    }

    pub fn remove(&mut self, e: &Expression, c: usize) {
        let sfactor = e[c];
        let efactor = self[c];

        for i in c..self.values.len() {
            self.values[i] *= sfactor;
            self.values[i] -= efactor * e.values[i];
        }

        self.result[0] = sfactor * self.result[0] - efactor * e.result[0];
        self.result[1] = sfactor * self.result[1] - efactor * e.result[1];

        let gcd = self.values.iter().chain(self.result.iter()).fold(0, |r, &v| greatest_common_divisor(r, v));
        for i in c..self.values.len() {
            self.values[i] /= gcd;
        }
        self.result[0] /= gcd;
        self.result[1] /= gcd;
    }

    fn x(&self) -> i32 {
        self.result[0]
    }

    fn y(&self) -> i32 {
        self.result[1]
    }
}

fn solve(expressions: &mut [Expression], size: usize) {
    let mut line = 0;
    let mut col = 0;

    loop {
        if col == size {
            break;
        };
        if line == expressions.len() {
            println!("PROUT");
            break;
        };

        if expressions[line][col] == 0 {
            if let Some(p) = expressions.iter().skip(line).position(|e| e[col] != 0) {
                expressions.swap(line, line + p);
            } else {
                col += 1;
            }
        } else {
            let (left, right) = expressions.split_at_mut(line + 1);
            for l in right {
                l.remove(&left[line], col);
            }
            line += 1;
            col += 1;
        }
    }
}

fn main() {
    let filename = args().nth(1).unwrap_or_else(|| "example".to_string());
    let rules = read_to_string(filename)
        .unwrap()
        .lines()
        .map(|s| Entry::from_str(s).unwrap())
        .collect::<Vec<_>>();
    let locations = {
        let mut v = rules
            .iter()
            .flat_map(|r| iter::once(r.0.as_str()).chain(r.1.locations()))
            .collect::<Vec<_>>();
        v.sort_by(|&l, &r| match (l, r) {
            (l, r) if l == r => Ordering::Equal,
            ("SHOVEL", "X") => Ordering::Less,
            ("X", "SHOVEL") | ("SHOVEL", _) | ("X", _) => Ordering::Greater,
            (_, "X") | (_, "SHOVEL") => Ordering::Less,
            (_, _) => l.cmp(r),
        });
        v.dedup();
        v
    };
    let mut expressions = rules
        .iter()
        .map(|r| Expression::from_rule(r, &locations))
        .collect::<Vec<_>>();

    solve(&mut expressions, locations.len());

    println!("Part 1: {},{}", expressions[expressions.len() - 2].x(), expressions[expressions.len() - 2].y());
    println!("Part 2: {},{}", expressions[expressions.len() - 1].x(), expressions[expressions.len() - 1].y());
}
