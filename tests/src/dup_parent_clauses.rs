//@ [!lean] skip

//! Regression test: two parent clauses that name the same trait.
//!
//! `core::num::nonzero::ZeroablePrimitive` requires `Copy` of `Self` and of its associated type
//! `NonZeroInner`. Both clauses are `Copy`, so their derived field names collided
//! (`markerCopyInst` twice), and Lean rejected the structure. Every use of the trait then
//! failed as an unknown identifier. The second clause is now numbered.

pub trait Zeroable: Copy {
    type Inner: Copy;
    fn inner(self) -> Self::Inner;
}

impl Zeroable for u32 {
    type Inner = u32;
    fn inner(self) -> u32 {
        self
    }
}

pub fn inner_of<T: Zeroable>(x: T) -> T::Inner {
    x.inner()
}

pub fn twice<T: Zeroable>(x: T) -> (T::Inner, T::Inner) {
    let a = x.inner();
    (a, a)
}

pub fn use_u32(x: u32) -> u32 {
    inner_of(x)
}
