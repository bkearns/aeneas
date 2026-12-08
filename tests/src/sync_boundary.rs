//@ [!lean] skip

//! Regression test for the `std::sync` and atomic boundary models.
//!
//! These types change state through a shared reference. Extracted code is pure, and a shared
//! reference is passed by value, so a value model would be unsound: after `store`, a value
//! model would still `load` the old value. The model is opaque instead. Each operation is an
//! uninterpreted function, so a proof about a caller holds for every value these can return.
//! That is a modelling boundary, not a specification of the operation.

use std::sync::atomic::{AtomicBool, AtomicU64, AtomicUsize, Ordering};
use std::sync::{Mutex, OnceLock, RwLock};

/// Counters as a cache keeps them.
pub struct Counters {
    pub hits: AtomicU64,
    pub live: AtomicUsize,
    pub warned: AtomicBool,
}

pub fn new_counters() -> Counters {
    Counters {
        hits: AtomicU64::new(0),
        live: AtomicUsize::new(0),
        warned: AtomicBool::new(false),
    }
}

pub fn record_hit(counters: &Counters) -> u64 {
    counters.hits.fetch_add(1, Ordering::Relaxed)
}

pub fn release(counters: &Counters) -> usize {
    counters.live.fetch_sub(1, Ordering::AcqRel)
}

pub fn first_warning(counters: &Counters) -> bool {
    !counters.warned.swap(true, Ordering::Relaxed)
}

pub fn read_hits(counters: &Counters) -> u64 {
    counters.hits.load(Ordering::Acquire)
}

pub fn reset_hits(counters: &Counters) {
    counters.hits.store(0, Ordering::Release)
}

/// A value behind a mutex, read and replaced under the lock.
pub fn bump(cell: &Mutex<u32>) -> u32 {
    let mut guard = cell.lock().expect("poisoned");
    *guard += 1;
    *guard
}

pub fn read_shared(cell: &RwLock<u32>) -> u32 {
    *cell.read().expect("poisoned")
}

pub fn write_shared(cell: &RwLock<u32>, value: u32) {
    *cell.write().expect("poisoned") = value;
}

pub fn make_cells() -> (Mutex<u32>, RwLock<u32>) {
    (Mutex::new(0), RwLock::new(0))
}

/// Lazy initialisation as process-wide settings use it.
pub fn configured(slot: &OnceLock<u64>) -> u64 {
    *slot.get_or_init(|| 7)
}

pub fn already_set(slot: &OnceLock<u64>) -> bool {
    slot.get().is_some()
}

pub fn fill(slot: &OnceLock<u64>, value: u64) -> bool {
    slot.set(value).is_ok()
}

pub fn empty_slot() -> OnceLock<u64> {
    OnceLock::new()
}

/// A type that holds itself through the boundary types, as ferrosa's cache directory does.
/// Lean rejects a recursive type nested inside an opaque type constructor, so this checks
/// that the boundary types unfold to carriers that do not mention their parameters.
pub struct Node {
    pub next: OnceLock<std::sync::Arc<Node>>,
    pub spare: Mutex<Option<Box<Node>>>,
}

pub fn has_next(node: &Node) -> bool {
    node.next.get().is_some()
}

/// A trait object inside the boundary types, as ferrosa's file-read hooks are kept.
/// `dyn Fn` lives in a higher universe, so this checks that the models are universe-polymorphic.
pub type Hooks = OnceLock<RwLock<Vec<std::sync::Arc<dyn Fn(u32) -> bool>>>>;

pub fn no_hooks() -> Hooks {
    OnceLock::new()
}
