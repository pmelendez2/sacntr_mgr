use super::strip_matching_quotes;

#[test]
fn matching_quotes_and_whitespace() {
    assert_eq!(strip_matching_quotes("  plain  "), "plain");
    assert_eq!(strip_matching_quotes("'two words'"), "two words");
    assert_eq!(strip_matching_quotes("\"two words\""), "two words");
    assert_eq!(strip_matching_quotes("'mismatch\""), "'mismatch\"");
}
