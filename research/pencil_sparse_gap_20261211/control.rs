// One-field mutation of a previously accepted ledger. The checker sees only
// the candidate ledger and the same witness log as in ordinary replay.
use std::fs;
use std::io::{self, Write};

struct Change<'a> {
    row: usize,
    offset: usize,
    len: usize,
    next: String,
    expected: &'a str,
    observed: String,
}

fn plan(text: &str) -> Result<Change<'_>, &'static str> {
    if text.contains('\r') || !text.ends_with('\n') {
        return Err("expected LF-terminated producer output");
    }
    let mut lines = text.lines();
    let header = lines.next().ok_or("no header")?;
    let columns: Vec<_> = header.split(',').collect();
    if columns.get(15) != Some(&"visits1")
        || columns.iter().filter(|&&s| s == "visits1").count() != 1
    {
        return Err("unexpected visits1 column");
    }
    let mut offset = header.len() + 1;
    for (i, line) in lines.enumerate() {
        let fields: Vec<_> = line.split(',').collect();
        if fields.len() != columns.len() {
            return Err("truncated row");
        }
        let raw = fields[15];
        let value = raw.parse::<usize>().map_err(|_| "noninteger visits1")?;
        if value != 0 {
            let next = value
                .checked_add(1)
                .ok_or("visit count overflow")?
                .to_string();
            let start: usize = fields[..15].iter().map(|s| s.len() + 1).sum();
            let mut observed = line.to_owned();
            observed.replace_range(start..start + raw.len(), &next);
            return Ok(Change {
                row: i + 2,
                offset: offset + start,
                len: raw.len(),
                next,
                expected: line,
                observed,
            });
        }
        offset += line.len() + 1;
    }
    Err("no positive first-block visit count")
}

impl Change<'_> {
    fn plant(&self, text: &str) -> String {
        let mut copy = text.to_owned();
        copy.replace_range(self.offset..self.offset + self.len, &self.next);
        copy
    }
    fn confirm(
        &self,
        original: &str,
        altered: &str,
        status: &str,
        diagnostic: &str,
    ) -> Result<(), &'static str> {
        if status != "101\n" {
            return Err("checker did not exit with assertion status");
        }
        // Check the prefix and suffix separately. An unrelated difference
        // anywhere, including after the first rejection, invalidates the test.
        let start = self.offset;
        if !altered.starts_with(&original[..start])
            || !altered[start..].starts_with(&self.next)
            || altered[start + self.next.len()..] != original[start + self.len..]
        {
            return Err("mutation is not the single scheduled increment");
        }
        let mut lines = diagnostic.lines();
        if lines.next() != Some(format!("expected={}", self.expected).as_str())
            || lines.next() != Some(format!("observed={}", self.observed).as_str())
            || !lines.any(|s| s == "record differs")
        {
            return Err("checker did not reject the intended record");
        }
        Ok(())
    }
}
fn create(path: &str, bytes: &str) -> io::Result<()> {
    fs::File::create_new(path)?.write_all(bytes.as_bytes())
}
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mut args = std::env::args().skip(1);
    let operation = args.next().ok_or("plant or verify")?;
    let input = args.next().ok_or("original ledger path")?;
    if args.next().is_some() {
        return Err("unexpected argument".into());
    }
    let original = fs::read_to_string(input)?;
    let change = plan(&original)?;
    match operation.as_str() {
        "plant" => {
            create("altered.csv", &change.plant(&original))?;
            create("row.txt", &format!("{}\n", change.row))?;
        }
        "verify" => {
            if fs::read_to_string("row.txt")? != format!("{}\n", change.row) {
                return Err("recorded row number changed".into());
            }
            change.confirm(
                &original,
                &fs::read_to_string("altered.csv")?,
                &fs::read_to_string("altered-status.txt")?,
                &fs::read_to_string("altered-review.txt")?,
            )?;
            println!(
                "rejected row {} at visits1\nexpected={}\nobserved={}",
                change.row, change.expected, change.observed
            );
        }
        _ => return Err("expected plant or verify".into()),
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    const HEADER:&str="case,policy,degree,add,mul,inv,tests,keys,probes,shifts,writes,inserted,deleted,hits1,hits2,visits1,tail\n";
    const ROW: &str = "dummy,given,1,0,0,0,0,0,0,0,0,0,0,0,0,";
    fn ledger() -> String {
        format!("{HEADER}{ROW}0,\n{ROW}9,4:1|8:2\n{ROW}1,\n")
    }
    fn reason(c: &Change) -> String {
        format!(
            "expected={}\nobserved={}\n\nthread 'main' panicked at checker.rs\nrecord differs\n",
            c.expected, c.observed
        )
    }
    #[test]
    fn exact_increment_can_change_digit_count() {
        let original = ledger();
        let c = plan(&original).unwrap();
        assert_eq!(c.row, 3);
        let copy = c.plant(&original);
        assert_eq!(copy, original.replace(",9,4:", ",10,4:"));
        c.confirm(&original, &copy, "101\n", &reason(&c)).unwrap();
    }
    #[test]
    fn wrong_failure_is_not_evidence() {
        let original = ledger();
        let c = plan(&original).unwrap();
        let copy = c.plant(&original);
        for log in [
            "record differs\n",
            "expected=x\nobserved=y\nrecord differs\n",
        ] {
            assert!(c.confirm(&original, &copy, "101\n", log).is_err());
        }
        assert!(c.confirm(&original, &copy, "124\n", &reason(&c)).is_err());
    }
    #[test]
    fn reject_second_edit_before_or_after_target() {
        let original = ledger();
        let c = plan(&original).unwrap();
        let copy = c.plant(&original);
        for other in [
            original.clone(),
            copy.replacen("dummy", "other", 1),
            copy.replace("8:2", "8:1"),
            copy.trim_end().to_owned(),
            String::new(),
        ] {
            assert!(c.confirm(&original, &other, "101\n", &reason(&c)).is_err());
        }
    }
    #[test]
    fn reject_empty_bad_schema_and_missing_visit() {
        for text in [
            String::new(),
            ledger().replace("visits1", "visits2"),
            format!("{HEADER}{ROW}0,\n"),
            format!("{HEADER}{ROW}bad,\n"),
        ] {
            assert!(plan(&text).is_err());
        }
    }
}
