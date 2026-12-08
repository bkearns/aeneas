/- `alloc::sync::Weak`: a modelling boundary, not a specification.

`Arc<T>` is `T` here (Alloc/Sync.lean), and that model does not track the reference count.
Whether a `Weak` still upgrades depends on exactly that count: `upgrade` returns `Some` while a
strong `Arc` exists and `None` after the last one is dropped. Nothing in the extracted values
says which, so `Weak` is opaque and its operations are uninterpreted.

What the model does not capture, and what a proof must therefore not use:

* **Whether `upgrade` succeeds, or what it returns.** A proof about a caller must hold for
  `none` and for every `some`. In particular nothing ties `upgrade (downgrade a)` to `a`.
* **Calls are functions of their arguments.** Two `upgrade`s of the same `Weak` are equal in
  the model. In Rust the first can return `Some` and a later one `None`, once the last strong
  `Arc` is dropped in between. A proof must not relate two calls on the same handle.
* **No `sorryAx` marks such a proof.** The `sorry` stubs these replace showed it under
  `#print axioms`; an `opaque` adds no axiom. This is why `Weak` is counted as a boundary
  model (`BoundaryManifest.lean`), never as closed.

`Weak T` unfolds to an opaque carrier that does not mention `T`, as the `std::sync` types do,
so a type can hold a `Weak` to itself (a child's back-pointer to its parent). The allocator
parameter and its `Clone` clause are dropped, as they are for `Arc`.
-/
module
public import Aeneas.Std.Alloc.Sync
public import Aeneas.Std.Core.Core
public import Aeneas.Std.Core.Result
public section

namespace Aeneas.Std

open Result

/-- What a `Weak` holds: opaque, and independent of `T`. -/
opaque alloc.sync.WeakState : Type

@[expose, rust_type "alloc::sync::Weak" (keepParams := [true, false]) (body := .opaque)]
def alloc.sync.Weak (_T : Type _) : Type := alloc.sync.WeakState

@[rust_fun "alloc::sync::{alloc::sync::Arc<@T>}::downgrade"
    (keepParams := [true, false]) (keepTraitClauses := [false])]
opaque alloc.sync.Arc.downgrade {T : Type _} : alloc.sync.Arc T → Result (alloc.sync.Weak T)

@[rust_fun "alloc::sync::{alloc::sync::Weak<@T, alloc::alloc::Global>}::new"]
opaque alloc.sync.WeakTGlobal.new (T : Type _) : Result (alloc.sync.Weak T)

@[rust_fun "alloc::sync::{alloc::sync::Weak<@T, @A>}::upgrade"
    (keepParams := [true, false]) (keepTraitClauses := [false])]
opaque alloc.sync.Weak.upgrade {T : Type _} :
  alloc.sync.Weak T → Result (Option (alloc.sync.Arc T))

@[rust_fun "alloc::sync::{core::clone::Clone<alloc::sync::Weak<@T, @A>>}::clone"
    (keepParams := [true, false]) (keepTraitClauses := [false])]
opaque alloc.sync.Weak.Insts.CoreCloneClone.clone {T : Type _} :
  alloc.sync.Weak T → Result (alloc.sync.Weak T)

/-- Trait instance -/
@[expose, reducible, rust_trait_impl "core::clone::Clone<alloc::sync::Weak<@T, @A>>"
    (keepParams := [true, false]) (keepTraitClauses := [false])]
def alloc.sync.Weak.Insts.CoreCloneClone (T : Type _) : core.clone.Clone (alloc.sync.Weak T) := {
  clone := alloc.sync.Weak.Insts.CoreCloneClone.clone
}

end Aeneas.Std
