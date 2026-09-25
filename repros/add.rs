// Small, dependency-free compiler smoke input.
// Run: just run rustc --edition=2024 -Zunpretty=mir repros/add.rs
pub fn add_zero(x: i32) -> i32 {
    x + 0
}

fn main() {
    assert_eq!(add_zero(2), 2);
}
