//@ [!lean] skip

//! Regression test for the `alloc::sync::Weak` boundary model.
//!
//! `Arc` is a value model (`Arc T = T`), which does not track the reference count. Whether a
//! `Weak` still upgrades depends on that count, so `Weak` is opaque: `upgrade` is an
//! uninterpreted function, and a proof about a caller must hold whether it returns `Some` or
//! `None`. The shapes are the ones ferrosa uses: a back-pointer from a child to the structure
//! that owns it (sstable's resident cache), and a weak entry in a registry.

use std::sync::{Arc, Weak};

pub struct Pool {
    pub capacity: u64,
}

/// A buffer that returns itself to its pool, if the pool still exists.
pub struct Buffer {
    pub len: u64,
    pub pool: Weak<Pool>,
}

pub fn lend(pool: &Arc<Pool>, len: u64) -> Buffer {
    Buffer {
        len,
        pool: Arc::downgrade(pool),
    }
}

pub fn pool_capacity(buf: &Buffer) -> Option<u64> {
    buf.pool.upgrade().map(|p| p.capacity)
}

pub fn orphan(len: u64) -> Buffer {
    Buffer {
        len,
        pool: Weak::new(),
    }
}

pub fn share(buf: &Buffer) -> Weak<Pool> {
    buf.pool.clone()
}

/// A node that points back at its parent, the self-referential shape.
pub struct Node {
    pub id: u32,
    pub parent: Weak<Node>,
}

pub fn parent_id(node: &Node) -> u32 {
    match node.parent.upgrade() {
        Some(p) => p.id,
        None => 0,
    }
}
