//! Regression test for the `arc_swap` boundary model.
//!
//! `ArcSwap` replaces the value it holds through a shared reference, so like `std::sync` it
//! can only be modelled opaquely: every operation is an uninterpreted function, and nothing is
//! claimed about which value a `load` returns. This file uses the API surface ferrosa uses
//! (sstable's resident cache and file-descriptor cache), so that each item extracts against
//! the model instead of a `sorry` stub.

use arc_swap::{ArcSwap, ArcSwapOption};
use std::sync::Arc;

pub struct Config {
    pub limit: u64,
}

pub fn new_config(limit: u64) -> ArcSwap<Config> {
    ArcSwap::from_pointee(Config { limit })
}

pub fn from_arc(config: Arc<Config>) -> ArcSwap<Config> {
    ArcSwap::from(config)
}

pub fn current_limit(cell: &ArcSwap<Config>) -> u64 {
    cell.load().limit
}

pub fn snapshot(cell: &ArcSwap<Config>) -> Arc<Config> {
    cell.load_full()
}

pub fn replace(cell: &ArcSwap<Config>, limit: u64) {
    cell.store(Arc::new(Config { limit }))
}

pub fn exchange(cell: &ArcSwap<Config>, next: Arc<Config>) -> Arc<Config> {
    cell.swap(next)
}

pub fn replace_if(cell: &ArcSwap<Config>, seen: &Arc<Config>, next: Arc<Config>) -> u64 {
    let prev = cell.compare_and_swap(seen, next);
    prev.limit
}

pub fn nothing_yet() -> ArcSwapOption<Config> {
    ArcSwapOption::empty()
}

pub fn maybe_limit(cell: &ArcSwapOption<Config>) -> Option<u64> {
    cell.load_full().map(|c| c.limit)
}

pub fn fill(cell: &ArcSwapOption<Config>, limit: u64) {
    cell.store(Some(Arc::new(Config { limit })))
}
