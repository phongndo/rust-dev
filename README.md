# rust-dev

My Rust compiler setup. `./setup` links `checkout/` into `../rust`, hidden from Git there, and
the tools load on `cd`. For a worktree, `./setup <path>`.

Then it's Rust's own `./x`: `./x build library`, `./x test tests/ui/parser`.
