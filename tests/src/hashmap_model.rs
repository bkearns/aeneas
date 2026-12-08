//@ [!lean] skip

//! Regression test for the `HashMap` model.
//!
//! `HashMap<K, V>` had no model, so every crate that named it got an opaque `sorry` for
//! the type and one for each method it called. The model is the map a `HashMap` stands
//! for: an association list with at most one entry per key. The hasher decides where an
//! entry is stored, never which entries there are, so the model does not track it.
//!
//! What the model leaves out is iteration order, which depends on the hasher's random
//! keys. No iteration method is modelled.

use std::collections::HashMap;

/// `new`, `insert` and `get`: a value inserted under a key is read back.
pub fn insert_then_get(key: u32, value: u64) -> Option<u64> {
    let mut map = HashMap::new();
    map.insert(key, value);
    match map.get(&key) {
        Some(found) => Some(*found),
        None => None,
    }
}

/// `insert` on a present key replaces the value and hands back the old one.
pub fn replace(map: &mut HashMap<u32, u64>, key: u32, value: u64) -> Option<u64> {
    map.insert(key, value)
}

/// `remove` takes the entry out and returns its value; the key is then absent.
pub fn take(map: &mut HashMap<u32, u64>, key: u32) -> (Option<u64>, bool) {
    let removed = map.remove(&key);
    (removed, map.contains_key(&key))
}

/// `len` and `is_empty` count entries, not insertions.
pub fn count(map: &HashMap<u32, u64>) -> (usize, bool) {
    (map.len(), map.is_empty())
}

/// `clone` copies the entries; the copy is independent of the original.
pub fn snapshot(map: &HashMap<u32, u64>) -> HashMap<u32, u64> {
    map.clone()
}
