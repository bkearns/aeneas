/- `arc_swap`: a modelling boundary, not a specification.

`ArcSwap` replaces the `Arc` it holds through a shared reference (`store`, `swap`,
`compare_and_swap` take `&self`). As with `std::sync` (Std/Sync.lean), a value model would be
unsound: extracted code passes a shared reference by value, so a `load` after a `store` would
see the old value. Every type here is an opaque carrier and every operation is uninterpreted.
A proof about a caller holds for any value these could return; nothing is claimed about which
`Arc` a `load` returns, or about the hybrid strategy's debts and generations.

What is kept as aeneas emits it: the traits (`RefCnt`, `Strategy`, `InnerStrategy`,
`Protected`, `CaS`, `AsRaw`, `Config`) and their impls. They are structures of operations, and
the operations they hold are the opaque functions below. `DefaultConfig` is a unit struct, so
its `Default` is a value model (`ok ()`), which is exact. So is its `USE_FAST`
(`ok true`, as arc-swap 1.9.1 sets it): aeneas extracted that constant's value
before this model existed, and an opaque one would claim less than the code it
replaces.

The declarations below were produced by aeneas from `tests/src/arc_swap_boundary` (arc-swap
1.9.1, the version ferrosa locks) and then made opaque, so their names and trait-clause shapes
are the ones extraction expects.
-/
module
public import Aeneas.Std.Std.Sync
public import Aeneas.Std.Core.Borrow
public import Aeneas.Std.Core.CoreOption
public import Aeneas.Std.Alloc
public section

namespace Aeneas.Std

open Result

/-- Trait declaration: [arc_swap::as_raw::sealed::Sealed]
    Name pattern: [arc_swap::as_raw::sealed::Sealed] -/
@[rust_trait "arc_swap::as_raw::sealed::Sealed"]
structure arc_swap.as_raw.sealed.Sealed (Self : Type) where

/-- Trait declaration: [arc_swap::as_raw::AsRaw]
    Name pattern: [arc_swap::as_raw::AsRaw] -/
@[rust_trait "arc_swap::as_raw::AsRaw" (parentClauses := ["sealedSealedInst"])]
structure arc_swap.as_raw.AsRaw (Self : Type) (T : Type) where
  sealedSealedInst : arc_swap.as_raw.sealed.Sealed Self
  as_raw : Self → Result (MutRawPtr T)

/-- Trait declaration: [arc_swap::ref_cnt::RefCnt]
    Name pattern: [arc_swap::ref_cnt::RefCnt] -/
@[rust_trait "arc_swap::ref_cnt::RefCnt"
  (parentClauses := ["corecloneCloneInst"])]
structure arc_swap.ref_cnt.RefCnt (Self : Type) (Self_Base : Type) where
  corecloneCloneInst : core.clone.Clone Self
  into_ptr : Self → Result (MutRawPtr Self_Base)
  as_ptr : Self → Result (MutRawPtr Self_Base)
  from_ptr : ConstRawPtr Self_Base → Result Self

/-- Trait implementation: [arc_swap::as_raw::{impl arc_swap::as_raw::sealed::Sealed for &'_0 T}]
    Name pattern: [arc_swap::as_raw::sealed::Sealed<&'0 @T>] -/
@[expose, reducible, rust_trait_impl "arc_swap::as_raw::sealed::Sealed<&'0 @T>"]
def Shared0T.Insts.Arc_swapAs_rawSealedSealed {T : Type _} {Clause0_Base :
  Type _} (_ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Clause0_Base) :
  arc_swap.as_raw.sealed.Sealed T := {
}

/-- [arc_swap::as_raw::{impl arc_swap::as_raw::AsRaw<Clause0_Base> for &'_0 T}::as_raw]:
    Name pattern: [arc_swap::as_raw::{arc_swap::as_raw::AsRaw<&'0 @T, @Clause0_Base>}::as_raw] -/
@[rust_fun
  "arc_swap::as_raw::{arc_swap::as_raw::AsRaw<&'0 @T, @Clause0_Base>}::as_raw"]
opaque Shared0T.Insts.Arc_swapAs_rawAsRaw.as_raw
  {T : Type _} {Clause0_Base : Type _} (ref_cntRefCntInst :
  arc_swap.ref_cnt.RefCnt T Clause0_Base) :
  T → Result (MutRawPtr Clause0_Base)

/-- Trait implementation: [arc_swap::as_raw::{impl arc_swap::as_raw::AsRaw<Clause0_Base> for &'_0 T}]
    Name pattern: [arc_swap::as_raw::AsRaw<&'0 @T, @Clause0_Base>] -/
@[expose, reducible, rust_trait_impl "arc_swap::as_raw::AsRaw<&'0 @T, @Clause0_Base>"]
def Shared0T.Insts.Arc_swapAs_rawAsRaw {T : Type _} {Clause0_Base : Type _}
  (ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Clause0_Base) :
  arc_swap.as_raw.AsRaw T Clause0_Base := {
  sealedSealedInst := Shared0T.Insts.Arc_swapAs_rawSealedSealed
    ref_cntRefCntInst
  as_raw := Shared0T.Insts.Arc_swapAs_rawAsRaw.as_raw ref_cntRefCntInst
}

/-- [arc_swap::Guard]
    Name pattern: [arc_swap::Guard] -/
opaque arc_swap.GuardState : Type

@[expose, rust_type "arc_swap::Guard" (body := .opaque)]
def arc_swap.Guard
  (_T : Type _) (_S : Type _) (_Clause0_Base : Type _) (_Clause1_Clause0_Protected : Type _) (_Clause1_Clause0_Clause0_Base : Type _) (_Clause1_Clause1_Base : Type _) :
  Type := arc_swap.GuardState

/-- Trait declaration: [arc_swap::strategy::sealed::Protected]
    Name pattern: [arc_swap::strategy::sealed::Protected] -/
@[rust_trait "arc_swap::strategy::sealed::Protected"
  (parentClauses := ["coreborrowBorrowInst"])]
structure arc_swap.strategy.sealed.Protected (Self : Type) (T : Type) where
  coreborrowBorrowInst : core.borrow.Borrow Self T
  into_inner : Self → Result T
  from_inner : T → Result Self

/-- Trait declaration: [arc_swap::strategy::sealed::InnerStrategy]
    Name pattern: [arc_swap::strategy::sealed::InnerStrategy] -/
@[rust_trait "arc_swap::strategy::sealed::InnerStrategy"
  (parentClauses := ["ref_cntRefCntInst", "ProtectedInst"])]
structure arc_swap.strategy.sealed.InnerStrategy (Self : Type) (T : Type)
  (Self_Protected : Type) (Self_Clause0_Base : Type) where
  ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Self_Clause0_Base
  ProtectedInst : arc_swap.strategy.sealed.Protected Self_Protected T
  load : Self → core.sync.atomic.Atomic (MutRawPtr Self_Clause0_Base)
    (core.sync.atomic.private.Align8 (MutRawPtr Self_Clause0_Base)) → Result
    Self_Protected
  wait_for_readers : Self → ConstRawPtr Self_Clause0_Base →
    core.sync.atomic.Atomic (MutRawPtr Self_Clause0_Base)
    (core.sync.atomic.private.Align8 (MutRawPtr Self_Clause0_Base)) → Result
    Unit

/-- Trait declaration: [arc_swap::strategy::Strategy]
    Name pattern: [arc_swap::strategy::Strategy] -/
@[rust_trait "arc_swap::strategy::Strategy"
  (parentClauses := ["sealedInnerStrategyInst", "ref_cntRefCntInst"])]
structure arc_swap.strategy.Strategy (Self : Type) (T : Type)
  (Self_Clause0_Protected : Type) (Self_Clause0_Clause0_Base : Type)
  (Self_Clause1_Base : Type) where
  sealedInnerStrategyInst : arc_swap.strategy.sealed.InnerStrategy Self T
    Self_Clause0_Protected Self_Clause0_Clause0_Base
  ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Self_Clause1_Base

/-- [arc_swap::{impl core::ops::deref::Deref<T> for arc_swap::Guard<T, S, Clause0_Base, Clause1_Clause0_Protected, Clause1_Clause0_Clause0_Base, Clause1_Clause1_Base>}::deref]:
    Name pattern: [arc_swap::{core::ops::deref::Deref<arc_swap::Guard<@T, @S, @Clause0_Base, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base>, @T>}::deref] -/
@[rust_fun
  "arc_swap::{core::ops::deref::Deref<arc_swap::Guard<@T, @S, @Clause0_Base, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base>, @T>}::deref"]
opaque arc_swap.Guard.Insts.CoreOpsDerefDeref.deref
  {T : Type _} {S : Type _} {Clause0_Base : Type _} {Clause1_Clause0_Protected
  : Type _} {Clause1_Clause0_Clause0_Base : Type _} {Clause1_Clause1_Base :
  Type _} (ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Clause0_Base)
  (strategyStrategyInst : arc_swap.strategy.Strategy S T
  Clause1_Clause0_Protected Clause1_Clause0_Clause0_Base Clause1_Clause1_Base)
  :
  arc_swap.Guard T S Clause0_Base Clause1_Clause0_Protected
    Clause1_Clause0_Clause0_Base Clause1_Clause1_Base → Result T

/-- [arc_swap::ArcSwapAny]
    Name pattern: [arc_swap::ArcSwapAny] -/
opaque arc_swap.ArcSwapAnyState : Type

@[expose, rust_type "arc_swap::ArcSwapAny" (body := .opaque)]
def arc_swap.ArcSwapAny
  (_T : Type _) (_S : Type _) (_Clause0_Base : Type _) (_Clause1_Clause0_Protected : Type _) (_Clause1_Clause0_Clause0_Base : Type _) (_Clause1_Clause1_Base : Type _) :
  Type := arc_swap.ArcSwapAnyState

/-- [arc_swap::{impl core::convert::From<T> for arc_swap::ArcSwapAny<T, S, Clause0_Base, Clause2_Clause0_Protected, Clause2_Clause0_Clause0_Base, Clause2_Clause1_Base>}::from]:
    Name pattern: [arc_swap::{core::convert::From<arc_swap::ArcSwapAny<@T, @S, @Clause0_Base, @Clause2_Clause0_Protected, @Clause2_Clause0_Clause0_Base, @Clause2_Clause1_Base>, @T>}::from] -/
@[rust_fun
  "arc_swap::{core::convert::From<arc_swap::ArcSwapAny<@T, @S, @Clause0_Base, @Clause2_Clause0_Protected, @Clause2_Clause0_Clause0_Base, @Clause2_Clause1_Base>, @T>}::from"]
opaque arc_swap.ArcSwapAny.Insts.CoreConvertFrom.from
  {T : Type _} {S : Type _} {Clause0_Base : Type _} {Clause2_Clause0_Protected
  : Type _} {Clause2_Clause0_Clause0_Base : Type _} {Clause2_Clause1_Base :
  Type _} (ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Clause0_Base)
  (coredefaultDefaultInst : core.default.Default S) (strategyStrategyInst :
  arc_swap.strategy.Strategy S T Clause2_Clause0_Protected
  Clause2_Clause0_Clause0_Base Clause2_Clause1_Base) :
  T → Result (arc_swap.ArcSwapAny T S Clause0_Base Clause2_Clause0_Protected
    Clause2_Clause0_Clause0_Base Clause2_Clause1_Base)

/-- [arc_swap::{arc_swap::ArcSwapAny<T, S, Clause0_Base, Clause1_Clause0_Protected, Clause1_Clause0_Clause0_Base, Clause1_Clause1_Base>}::load_full]:
    Name pattern: [arc_swap::{arc_swap::ArcSwapAny<@T, @S, @Clause0_Base, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base>}::load_full] -/
@[rust_fun
  "arc_swap::{arc_swap::ArcSwapAny<@T, @S, @Clause0_Base, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base>}::load_full"]
opaque arc_swap.ArcSwapAny.load_full
  {T : Type _} {S : Type _} {Clause0_Base : Type _} {Clause1_Clause0_Protected
  : Type _} {Clause1_Clause0_Clause0_Base : Type _} {Clause1_Clause1_Base :
  Type _} (ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Clause0_Base)
  (strategyStrategyInst : arc_swap.strategy.Strategy S T
  Clause1_Clause0_Protected Clause1_Clause0_Clause0_Base Clause1_Clause1_Base)
  :
  arc_swap.ArcSwapAny T S Clause0_Base Clause1_Clause0_Protected
    Clause1_Clause0_Clause0_Base Clause1_Clause1_Base → Result T

/-- [arc_swap::{arc_swap::ArcSwapAny<T, S, Clause0_Base, Clause1_Clause0_Protected, Clause1_Clause0_Clause0_Base, Clause1_Clause1_Base>}::load]:
    Name pattern: [arc_swap::{arc_swap::ArcSwapAny<@T, @S, @Clause0_Base, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base>}::load] -/
@[rust_fun
  "arc_swap::{arc_swap::ArcSwapAny<@T, @S, @Clause0_Base, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base>}::load"]
opaque arc_swap.ArcSwapAny.load
  {T : Type _} {S : Type _} {Clause0_Base : Type _} {Clause1_Clause0_Protected
  : Type _} {Clause1_Clause0_Clause0_Base : Type _} {Clause1_Clause1_Base :
  Type _} (ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Clause0_Base)
  (strategyStrategyInst : arc_swap.strategy.Strategy S T
  Clause1_Clause0_Protected Clause1_Clause0_Clause0_Base Clause1_Clause1_Base)
  :
  arc_swap.ArcSwapAny T S Clause0_Base Clause1_Clause0_Protected
    Clause1_Clause0_Clause0_Base Clause1_Clause1_Base → Result
    (arc_swap.Guard T S Clause0_Base Clause1_Clause0_Protected
    Clause1_Clause0_Clause0_Base Clause1_Clause1_Base)

/-- [arc_swap::{arc_swap::ArcSwapAny<T, S, Clause0_Base, Clause1_Clause0_Protected, Clause1_Clause0_Clause0_Base, Clause1_Clause1_Base>}::store]:
    Name pattern: [arc_swap::{arc_swap::ArcSwapAny<@T, @S, @Clause0_Base, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base>}::store] -/
@[rust_fun
  "arc_swap::{arc_swap::ArcSwapAny<@T, @S, @Clause0_Base, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base>}::store"]
opaque arc_swap.ArcSwapAny.store
  {T : Type _} {S : Type _} {Clause0_Base : Type _} {Clause1_Clause0_Protected
  : Type _} {Clause1_Clause0_Clause0_Base : Type _} {Clause1_Clause1_Base :
  Type _} (ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Clause0_Base)
  (strategyStrategyInst : arc_swap.strategy.Strategy S T
  Clause1_Clause0_Protected Clause1_Clause0_Clause0_Base Clause1_Clause1_Base)
  :
  arc_swap.ArcSwapAny T S Clause0_Base Clause1_Clause0_Protected
    Clause1_Clause0_Clause0_Base Clause1_Clause1_Base → T → Result Unit

/-- [arc_swap::{arc_swap::ArcSwapAny<T, S, Clause0_Base, Clause1_Clause0_Protected, Clause1_Clause0_Clause0_Base, Clause1_Clause1_Base>}::swap]:
    Name pattern: [arc_swap::{arc_swap::ArcSwapAny<@T, @S, @Clause0_Base, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base>}::swap] -/
@[rust_fun
  "arc_swap::{arc_swap::ArcSwapAny<@T, @S, @Clause0_Base, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base>}::swap"]
opaque arc_swap.ArcSwapAny.swap
  {T : Type _} {S : Type _} {Clause0_Base : Type _} {Clause1_Clause0_Protected
  : Type _} {Clause1_Clause0_Clause0_Base : Type _} {Clause1_Clause1_Base :
  Type _} (ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Clause0_Base)
  (strategyStrategyInst : arc_swap.strategy.Strategy S T
  Clause1_Clause0_Protected Clause1_Clause0_Clause0_Base Clause1_Clause1_Base)
  :
  arc_swap.ArcSwapAny T S Clause0_Base Clause1_Clause0_Protected
    Clause1_Clause0_Clause0_Base Clause1_Clause1_Base → T → Result T

/-- Trait declaration: [arc_swap::strategy::sealed::CaS]
    Name pattern: [arc_swap::strategy::sealed::CaS] -/
@[rust_trait "arc_swap::strategy::sealed::CaS"
  (parentClauses := ["InnerStrategyInst", "ref_cntRefCntInst"])]
structure arc_swap.strategy.sealed.CaS (Self : Type) (T : Type)
  (Self_Clause0_Protected : Type) (Self_Clause0_Clause0_Base : Type)
  (Self_Clause1_Base : Type) where
  InnerStrategyInst : arc_swap.strategy.sealed.InnerStrategy Self T
    Self_Clause0_Protected Self_Clause0_Clause0_Base
  ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Self_Clause1_Base
  compare_and_swap : forall {C : Type} (_as_rawAsRawInst : arc_swap.as_raw.AsRaw
    C Self_Clause1_Base), Self → core.sync.atomic.Atomic (MutRawPtr
    Self_Clause1_Base) (core.sync.atomic.private.Align8 (MutRawPtr
    Self_Clause1_Base)) → C → T → Result Self_Clause0_Protected

/-- Trait declaration: [arc_swap::strategy::CaS]
    Name pattern: [arc_swap::strategy::CaS] -/
@[rust_trait "arc_swap::strategy::CaS"
  (parentClauses := ["sealedCaSInst", "ref_cntRefCntInst"])]
structure arc_swap.strategy.CaS (Self : Type) (T : Type)
  (Self_Clause0_Clause0_Protected : Type) (Self_Clause0_Clause0_Clause0_Base :
  Type) (Self_Clause0_Clause1_Base : Type) (Self_Clause1_Base : Type) where
  sealedCaSInst : arc_swap.strategy.sealed.CaS Self T
    Self_Clause0_Clause0_Protected Self_Clause0_Clause0_Clause0_Base
    Self_Clause0_Clause1_Base
  ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Self_Clause1_Base

/-- [arc_swap::{arc_swap::ArcSwapAny<T, S, Clause0_Base, Clause1_Clause0_Protected, Clause1_Clause0_Clause0_Base, Clause1_Clause1_Base>}::compare_and_swap]:
    Name pattern: [arc_swap::{arc_swap::ArcSwapAny<@T, @S, @Clause0_Base, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base>}::compare_and_swap] -/
@[rust_fun
  "arc_swap::{arc_swap::ArcSwapAny<@T, @S, @Clause0_Base, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base>}::compare_and_swap"]
opaque arc_swap.ArcSwapAny.compare_and_swap
  {T : Type _} {S : Type _} {C : Type _} {Clause0_Base : Type _}
  {Clause1_Clause0_Protected : Type _} {Clause1_Clause0_Clause0_Base : Type _}
  {Clause1_Clause1_Base : Type _} {Clause3_Clause0_Clause0_Protected : Type _}
  {Clause3_Clause0_Clause0_Clause0_Base : Type _} {Clause3_Clause0_Clause1_Base
  : Type _} {Clause3_Clause1_Base : Type _} (ref_cntRefCntInst :
  arc_swap.ref_cnt.RefCnt T Clause0_Base) (strategyStrategyInst :
  arc_swap.strategy.Strategy S T Clause1_Clause0_Protected
  Clause1_Clause0_Clause0_Base Clause1_Clause1_Base) (as_rawAsRawInst :
  arc_swap.as_raw.AsRaw C Clause0_Base) (strategyCaSInst :
  arc_swap.strategy.CaS S T Clause3_Clause0_Clause0_Protected
  Clause3_Clause0_Clause0_Clause0_Base Clause3_Clause0_Clause1_Base
  Clause3_Clause1_Base) :
  arc_swap.ArcSwapAny T S Clause0_Base Clause1_Clause0_Protected
    Clause1_Clause0_Clause0_Base Clause1_Clause1_Base → C → T → Result
    (arc_swap.Guard T S Clause0_Base Clause1_Clause0_Protected
    Clause1_Clause0_Clause0_Base Clause1_Clause1_Base)

/-- [arc_swap::{arc_swap::ArcSwapAny<alloc::sync::Arc<T>, S, T, Clause0_Clause0_Protected, Clause0_Clause0_Clause0_Base, Clause0_Clause1_Base>}::from_pointee]:
    Name pattern: [arc_swap::{arc_swap::ArcSwapAny<alloc::sync::Arc<@T>, @S, @T, @Clause0_Clause0_Protected, @Clause0_Clause0_Clause0_Base, @Clause0_Clause1_Base>}::from_pointee] -/
@[rust_fun
  "arc_swap::{arc_swap::ArcSwapAny<alloc::sync::Arc<@T>, @S, @T, @Clause0_Clause0_Protected, @Clause0_Clause0_Clause0_Base, @Clause0_Clause1_Base>}::from_pointee"]
opaque
  arc_swap.ArcSwapAnyArcSTClause0_Clause0_ProtectedClause0_Clause0_Clause0_BaseClause0_Clause1_Base.from_pointee
  {T : Type _} {S : Type _} {Clause0_Clause0_Protected : Type _}
  {Clause0_Clause0_Clause0_Base : Type _} {Clause0_Clause1_Base : Type _}
  (strategyStrategySArcClause0_Clause0_ProtectedClause0_Clause0_Clause0_BaseClause0_Clause1_BaseInst
  : arc_swap.strategy.Strategy S (alloc.sync.Arc T) Clause0_Clause0_Protected
  Clause0_Clause0_Clause0_Base Clause0_Clause1_Base) (coredefaultDefaultInst :
  core.default.Default S) :
  T → Result (arc_swap.ArcSwapAny (alloc.sync.Arc T) S T
    Clause0_Clause0_Protected Clause0_Clause0_Clause0_Base
    Clause0_Clause1_Base)

/-- [arc_swap::{arc_swap::ArcSwapAny<core::option::Option<alloc::sync::Arc<T>>, S, T, Clause0_Clause0_Protected, Clause0_Clause0_Clause0_Base, Clause0_Clause1_Base>}::empty]:
    Name pattern: [arc_swap::{arc_swap::ArcSwapAny<core::option::Option<alloc::sync::Arc<@T>>, @S, @T, @Clause0_Clause0_Protected, @Clause0_Clause0_Clause0_Base, @Clause0_Clause1_Base>}::empty] -/
@[rust_fun
  "arc_swap::{arc_swap::ArcSwapAny<core::option::Option<alloc::sync::Arc<@T>>, @S, @T, @Clause0_Clause0_Protected, @Clause0_Clause0_Clause0_Base, @Clause0_Clause1_Base>}::empty"]
opaque
  arc_swap.ArcSwapAnyOptionArcSTClause0_Clause0_ProtectedClause0_Clause0_Clause0_BaseClause0_Clause1_Base.empty
  {T : Type _} {S : Type _} {Clause0_Clause0_Protected : Type _}
  {Clause0_Clause0_Clause0_Base : Type _} {Clause0_Clause1_Base : Type _}
  (strategyStrategySOptionArcClause0_Clause0_ProtectedClause0_Clause0_Clause0_BaseClause0_Clause1_BaseInst
  : arc_swap.strategy.Strategy S (Option (alloc.sync.Arc T))
  Clause0_Clause0_Protected Clause0_Clause0_Clause0_Base Clause0_Clause1_Base)
  (coredefaultDefaultInst : core.default.Default S) :
  Result (arc_swap.ArcSwapAny (Option (alloc.sync.Arc T)) S T
    Clause0_Clause0_Protected Clause0_Clause0_Clause0_Base
    Clause0_Clause1_Base)

/-- [arc_swap::ref_cnt::{impl arc_swap::ref_cnt::RefCnt<T> for alloc::sync::Arc<T>}::from_ptr]:
    Name pattern: [arc_swap::ref_cnt::{arc_swap::ref_cnt::RefCnt<alloc::sync::Arc<@T>, @T>}::from_ptr] -/
@[rust_fun
  "arc_swap::ref_cnt::{arc_swap::ref_cnt::RefCnt<alloc::sync::Arc<@T>, @T>}::from_ptr"]
opaque alloc.sync.Arc.Insts.Arc_swapRef_cntRefCnt.from_ptr
  {T : Type _} : ConstRawPtr T → Result (alloc.sync.Arc T)

/-- [arc_swap::ref_cnt::{impl arc_swap::ref_cnt::RefCnt<T> for alloc::sync::Arc<T>}::as_ptr]:
    Name pattern: [arc_swap::ref_cnt::{arc_swap::ref_cnt::RefCnt<alloc::sync::Arc<@T>, @T>}::as_ptr] -/
@[rust_fun
  "arc_swap::ref_cnt::{arc_swap::ref_cnt::RefCnt<alloc::sync::Arc<@T>, @T>}::as_ptr"]
opaque alloc.sync.Arc.Insts.Arc_swapRef_cntRefCnt.as_ptr
  {T : Type _} : alloc.sync.Arc T → Result (MutRawPtr T)

/-- [arc_swap::ref_cnt::{impl arc_swap::ref_cnt::RefCnt<T> for alloc::sync::Arc<T>}::into_ptr]:
    Name pattern: [arc_swap::ref_cnt::{arc_swap::ref_cnt::RefCnt<alloc::sync::Arc<@T>, @T>}::into_ptr] -/
@[rust_fun
  "arc_swap::ref_cnt::{arc_swap::ref_cnt::RefCnt<alloc::sync::Arc<@T>, @T>}::into_ptr"]
opaque alloc.sync.Arc.Insts.Arc_swapRef_cntRefCnt.into_ptr
  {T : Type _} : alloc.sync.Arc T → Result (MutRawPtr T)

/-- Trait implementation: [arc_swap::ref_cnt::{impl arc_swap::ref_cnt::RefCnt<T> for alloc::sync::Arc<T>}]
    Name pattern: [arc_swap::ref_cnt::RefCnt<alloc::sync::Arc<@T>, @T>] -/
@[expose, reducible, rust_trait_impl
  "arc_swap::ref_cnt::RefCnt<alloc::sync::Arc<@T>, @T>"]
def alloc.sync.Arc.Insts.Arc_swapRef_cntRefCnt (T : Type _) :
  arc_swap.ref_cnt.RefCnt (alloc.sync.Arc T) T := {
  corecloneCloneInst := core.clone.CloneArc T
  into_ptr := alloc.sync.Arc.Insts.Arc_swapRef_cntRefCnt.into_ptr
  as_ptr := alloc.sync.Arc.Insts.Arc_swapRef_cntRefCnt.as_ptr
  from_ptr := alloc.sync.Arc.Insts.Arc_swapRef_cntRefCnt.from_ptr
}

/-- [arc_swap::ref_cnt::{impl arc_swap::ref_cnt::RefCnt<Clause0_Base> for core::option::Option<T>}::from_ptr]:
    Name pattern: [arc_swap::ref_cnt::{arc_swap::ref_cnt::RefCnt<core::option::Option<@T>, @Clause0_Base>}::from_ptr] -/
@[rust_fun
  "arc_swap::ref_cnt::{arc_swap::ref_cnt::RefCnt<core::option::Option<@T>, @Clause0_Base>}::from_ptr"]
opaque core.option.Option.Insts.Arc_swapRef_cntRefCnt.from_ptr
  {T : Type _} {Clause0_Base : Type _} (RefCntInst : arc_swap.ref_cnt.RefCnt T
  Clause0_Base) :
  ConstRawPtr Clause0_Base → Result (Option T)

/-- [arc_swap::ref_cnt::{impl arc_swap::ref_cnt::RefCnt<Clause0_Base> for core::option::Option<T>}::as_ptr]:
    Name pattern: [arc_swap::ref_cnt::{arc_swap::ref_cnt::RefCnt<core::option::Option<@T>, @Clause0_Base>}::as_ptr] -/
@[rust_fun
  "arc_swap::ref_cnt::{arc_swap::ref_cnt::RefCnt<core::option::Option<@T>, @Clause0_Base>}::as_ptr"]
opaque core.option.Option.Insts.Arc_swapRef_cntRefCnt.as_ptr
  {T : Type _} {Clause0_Base : Type _} (RefCntInst : arc_swap.ref_cnt.RefCnt T
  Clause0_Base) :
  Option T → Result (MutRawPtr Clause0_Base)

/-- [arc_swap::ref_cnt::{impl arc_swap::ref_cnt::RefCnt<Clause0_Base> for core::option::Option<T>}::into_ptr]:
    Name pattern: [arc_swap::ref_cnt::{arc_swap::ref_cnt::RefCnt<core::option::Option<@T>, @Clause0_Base>}::into_ptr] -/
@[rust_fun
  "arc_swap::ref_cnt::{arc_swap::ref_cnt::RefCnt<core::option::Option<@T>, @Clause0_Base>}::into_ptr"]
opaque core.option.Option.Insts.Arc_swapRef_cntRefCnt.into_ptr
  {T : Type _} {Clause0_Base : Type _} (RefCntInst : arc_swap.ref_cnt.RefCnt T
  Clause0_Base) :
  Option T → Result (MutRawPtr Clause0_Base)

/-- Trait implementation: [arc_swap::ref_cnt::{impl arc_swap::ref_cnt::RefCnt<Clause0_Base> for core::option::Option<T>}]
    Name pattern: [arc_swap::ref_cnt::RefCnt<core::option::Option<@T>, @Clause0_Base>] -/
@[expose, reducible, rust_trait_impl
  "arc_swap::ref_cnt::RefCnt<core::option::Option<@T>, @Clause0_Base>"]
def core.option.Option.Insts.Arc_swapRef_cntRefCnt {T : Type _} {Clause0_Base :
  Type _} (RefCntInst : arc_swap.ref_cnt.RefCnt T Clause0_Base) :
  arc_swap.ref_cnt.RefCnt (Option T) Clause0_Base := {
  corecloneCloneInst := core.option.Option.Insts.CoreCloneClone
    RefCntInst.corecloneCloneInst
  into_ptr := core.option.Option.Insts.Arc_swapRef_cntRefCnt.into_ptr
    RefCntInst
  as_ptr := core.option.Option.Insts.Arc_swapRef_cntRefCnt.as_ptr RefCntInst
  from_ptr := core.option.Option.Insts.Arc_swapRef_cntRefCnt.from_ptr
    RefCntInst
}

/-- [arc_swap::strategy::hybrid::HybridProtection]
    Name pattern: [arc_swap::strategy::hybrid::HybridProtection] -/
opaque arc_swap.strategy.hybrid.HybridProtectionState : Type

@[expose, rust_type "arc_swap::strategy::hybrid::HybridProtection" (body := .opaque)]
def arc_swap.strategy.hybrid.HybridProtection
  (_T : Type _) (_Clause0_Base : Type _) :
  Type := arc_swap.strategy.hybrid.HybridProtectionState

/-- [arc_swap::strategy::hybrid::{impl core::borrow::Borrow<T> for arc_swap::strategy::hybrid::HybridProtection<T, Clause0_Base>}::borrow]:
    Name pattern: [arc_swap::strategy::hybrid::{core::borrow::Borrow<arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @T>}::borrow] -/
@[rust_fun
  "arc_swap::strategy::hybrid::{core::borrow::Borrow<arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @T>}::borrow"]
opaque arc_swap.strategy.hybrid.HybridProtection.Insts.CoreBorrowBorrow.borrow
  {T : Type _} {Clause0_Base : Type _} (ref_cntRefCntInst :
  arc_swap.ref_cnt.RefCnt T Clause0_Base) :
  arc_swap.strategy.hybrid.HybridProtection T Clause0_Base → Result T

/-- Trait implementation: [arc_swap::strategy::hybrid::{impl core::borrow::Borrow<T> for arc_swap::strategy::hybrid::HybridProtection<T, Clause0_Base>}]
    Name pattern: [core::borrow::Borrow<arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @T>] -/
@[expose, reducible, rust_trait_impl
  "core::borrow::Borrow<arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @T>"]
def arc_swap.strategy.hybrid.HybridProtection.Insts.CoreBorrowBorrow {T :
  Type _} {Clause0_Base : Type _} (ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt
  T Clause0_Base) : core.borrow.Borrow
  (arc_swap.strategy.hybrid.HybridProtection T Clause0_Base) T := {
  borrow :=
    arc_swap.strategy.hybrid.HybridProtection.Insts.CoreBorrowBorrow.borrow
    ref_cntRefCntInst
}

/-- [arc_swap::strategy::hybrid::{impl arc_swap::strategy::sealed::Protected<T> for arc_swap::strategy::hybrid::HybridProtection<T, Clause0_Base>}::into_inner]:
    Name pattern: [arc_swap::strategy::hybrid::{arc_swap::strategy::sealed::Protected<arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @T>}::into_inner] -/
@[rust_fun
  "arc_swap::strategy::hybrid::{arc_swap::strategy::sealed::Protected<arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @T>}::into_inner"]
opaque
  arc_swap.strategy.hybrid.HybridProtection.Insts.Arc_swapStrategySealedProtected.into_inner
  {T : Type _} {Clause0_Base : Type _} (ref_cntRefCntInst :
  arc_swap.ref_cnt.RefCnt T Clause0_Base) :
  arc_swap.strategy.hybrid.HybridProtection T Clause0_Base → Result T

/-- [arc_swap::strategy::hybrid::{impl arc_swap::strategy::sealed::Protected<T> for arc_swap::strategy::hybrid::HybridProtection<T, Clause0_Base>}::from_inner]:
    Name pattern: [arc_swap::strategy::hybrid::{arc_swap::strategy::sealed::Protected<arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @T>}::from_inner] -/
@[rust_fun
  "arc_swap::strategy::hybrid::{arc_swap::strategy::sealed::Protected<arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @T>}::from_inner"]
opaque
  arc_swap.strategy.hybrid.HybridProtection.Insts.Arc_swapStrategySealedProtected.from_inner
  {T : Type _} {Clause0_Base : Type _} (ref_cntRefCntInst :
  arc_swap.ref_cnt.RefCnt T Clause0_Base) :
  T → Result (arc_swap.strategy.hybrid.HybridProtection T Clause0_Base)

/-- Trait implementation: [arc_swap::strategy::hybrid::{impl arc_swap::strategy::sealed::Protected<T> for arc_swap::strategy::hybrid::HybridProtection<T, Clause0_Base>}]
    Name pattern: [arc_swap::strategy::sealed::Protected<arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @T>] -/
@[expose, reducible, rust_trait_impl
  "arc_swap::strategy::sealed::Protected<arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @T>"]
def
  arc_swap.strategy.hybrid.HybridProtection.Insts.Arc_swapStrategySealedProtected
  {T : Type _} {Clause0_Base : Type _} (ref_cntRefCntInst :
  arc_swap.ref_cnt.RefCnt T Clause0_Base) : arc_swap.strategy.sealed.Protected
  (arc_swap.strategy.hybrid.HybridProtection T Clause0_Base) T := {
  coreborrowBorrowInst :=
    arc_swap.strategy.hybrid.HybridProtection.Insts.CoreBorrowBorrow
    ref_cntRefCntInst
  into_inner :=
    arc_swap.strategy.hybrid.HybridProtection.Insts.Arc_swapStrategySealedProtected.into_inner
    ref_cntRefCntInst
  from_inner :=
    arc_swap.strategy.hybrid.HybridProtection.Insts.Arc_swapStrategySealedProtected.from_inner
    ref_cntRefCntInst
}

/-- Trait declaration: [arc_swap::strategy::hybrid::Config]
    Name pattern: [arc_swap::strategy::hybrid::Config] -/
@[rust_trait "arc_swap::strategy::hybrid::Config" (consts := ["USE_FAST"])]
structure arc_swap.strategy.hybrid.Config (Self : Type) where
  USE_FAST : Result Bool

/-- [arc_swap::strategy::hybrid::DefaultConfig]
    Name pattern: [arc_swap::strategy::hybrid::DefaultConfig] -/
@[expose, reducible, rust_type "arc_swap::strategy::hybrid::DefaultConfig"]
def arc_swap.strategy.hybrid.DefaultConfig := Unit

/-- [arc_swap::strategy::hybrid::{impl core::default::Default for arc_swap::strategy::hybrid::DefaultConfig}::default]:
    Name pattern: [arc_swap::strategy::hybrid::{core::default::Default<arc_swap::strategy::hybrid::DefaultConfig>}::default] -/
@[expose, rust_fun
  "arc_swap::strategy::hybrid::{core::default::Default<arc_swap::strategy::hybrid::DefaultConfig>}::default"]
def arc_swap.strategy.hybrid.DefaultConfig.Insts.CoreDefaultDefault.default
  : Result arc_swap.strategy.hybrid.DefaultConfig := ok ()

/-- Trait implementation: [arc_swap::strategy::hybrid::{impl core::default::Default for arc_swap::strategy::hybrid::DefaultConfig}]
    Name pattern: [core::default::Default<arc_swap::strategy::hybrid::DefaultConfig>] -/
@[expose, reducible, rust_trait_impl
  "core::default::Default<arc_swap::strategy::hybrid::DefaultConfig>"]
def arc_swap.strategy.hybrid.DefaultConfig.Insts.CoreDefaultDefault :
  core.default.Default arc_swap.strategy.hybrid.DefaultConfig := {
  default :=
    arc_swap.strategy.hybrid.DefaultConfig.Insts.CoreDefaultDefault.default
}

/-- [arc_swap::strategy::hybrid::{impl arc_swap::strategy::hybrid::Config for arc_swap::strategy::hybrid::DefaultConfig}::USE_FAST]
    Name pattern: [arc_swap::strategy::hybrid::{arc_swap::strategy::hybrid::Config<arc_swap::strategy::hybrid::DefaultConfig>}::USE_FAST] -/
@[expose, rust_const
  "arc_swap::strategy::hybrid::{arc_swap::strategy::hybrid::Config<arc_swap::strategy::hybrid::DefaultConfig>}::USE_FAST"]
def arc_swap.strategy.hybrid.DefaultConfig.Insts.Arc_swapStrategyHybridConfig.USE_FAST
  : Result Bool := ok true

/-- Trait implementation: [arc_swap::strategy::hybrid::{impl arc_swap::strategy::hybrid::Config for arc_swap::strategy::hybrid::DefaultConfig}]
    Name pattern: [arc_swap::strategy::hybrid::Config<arc_swap::strategy::hybrid::DefaultConfig>] -/
@[expose, reducible, rust_trait_impl
  "arc_swap::strategy::hybrid::Config<arc_swap::strategy::hybrid::DefaultConfig>"]
def arc_swap.strategy.hybrid.DefaultConfig.Insts.Arc_swapStrategyHybridConfig :
  arc_swap.strategy.hybrid.Config arc_swap.strategy.hybrid.DefaultConfig := {
  USE_FAST :=
    arc_swap.strategy.hybrid.DefaultConfig.Insts.Arc_swapStrategyHybridConfig.USE_FAST
}

/-- [arc_swap::strategy::hybrid::HybridStrategy]
    Name pattern: [arc_swap::strategy::hybrid::HybridStrategy] -/
opaque arc_swap.strategy.hybrid.HybridStrategyState : Type

@[expose, rust_type "arc_swap::strategy::hybrid::HybridStrategy" (body := .opaque)]
def arc_swap.strategy.hybrid.HybridStrategy
  (_Cfg : Type _) :
  Type := arc_swap.strategy.hybrid.HybridStrategyState

/-- [arc_swap::strategy::hybrid::{impl core::default::Default for arc_swap::strategy::hybrid::HybridStrategy<Cfg>}::default]:
    Name pattern: [arc_swap::strategy::hybrid::{core::default::Default<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>>}::default] -/
@[rust_fun
  "arc_swap::strategy::hybrid::{core::default::Default<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>>}::default"]
opaque arc_swap.strategy.hybrid.HybridStrategy.Insts.CoreDefaultDefault.default
  {Cfg : Type _} (coredefaultDefaultInst : core.default.Default Cfg) :
  Result (arc_swap.strategy.hybrid.HybridStrategy Cfg)

/-- Trait implementation: [arc_swap::strategy::hybrid::{impl core::default::Default for arc_swap::strategy::hybrid::HybridStrategy<Cfg>}]
    Name pattern: [core::default::Default<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>>] -/
@[expose, reducible, rust_trait_impl
  "core::default::Default<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>>"]
def arc_swap.strategy.hybrid.HybridStrategy.Insts.CoreDefaultDefault {Cfg :
  Type _} (coredefaultDefaultInst : core.default.Default Cfg) :
  core.default.Default (arc_swap.strategy.hybrid.HybridStrategy Cfg) := {
  default :=
    arc_swap.strategy.hybrid.HybridStrategy.Insts.CoreDefaultDefault.default
    coredefaultDefaultInst
}

/-- [arc_swap::strategy::hybrid::{impl arc_swap::strategy::sealed::InnerStrategy<T, arc_swap::strategy::hybrid::HybridProtection<T, Clause0_Base>, Clause0_Base> for arc_swap::strategy::hybrid::HybridStrategy<Cfg>}::wait_for_readers]:
    Name pattern: [arc_swap::strategy::hybrid::{arc_swap::strategy::sealed::InnerStrategy<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>, @T, arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @Clause0_Base>}::wait_for_readers] -/
@[rust_fun
  "arc_swap::strategy::hybrid::{arc_swap::strategy::sealed::InnerStrategy<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>, @T, arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @Clause0_Base>}::wait_for_readers"]
opaque
  arc_swap.strategy.hybrid.HybridStrategy.Insts.Arc_swapStrategySealedInnerStrategyTHybridProtectionClause0_Base.wait_for_readers
  {T : Type _} {Cfg : Type _} {Clause0_Base : Type _} (ref_cntRefCntInst :
  arc_swap.ref_cnt.RefCnt T Clause0_Base) (ConfigInst :
  arc_swap.strategy.hybrid.Config Cfg) :
  arc_swap.strategy.hybrid.HybridStrategy Cfg → ConstRawPtr Clause0_Base →
    core.sync.atomic.Atomic (MutRawPtr Clause0_Base)
    (core.sync.atomic.private.Align8 (MutRawPtr Clause0_Base)) → Result Unit

/-- [arc_swap::strategy::hybrid::{impl arc_swap::strategy::sealed::InnerStrategy<T, arc_swap::strategy::hybrid::HybridProtection<T, Clause0_Base>, Clause0_Base> for arc_swap::strategy::hybrid::HybridStrategy<Cfg>}::load]:
    Name pattern: [arc_swap::strategy::hybrid::{arc_swap::strategy::sealed::InnerStrategy<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>, @T, arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @Clause0_Base>}::load] -/
@[rust_fun
  "arc_swap::strategy::hybrid::{arc_swap::strategy::sealed::InnerStrategy<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>, @T, arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @Clause0_Base>}::load"]
opaque
  arc_swap.strategy.hybrid.HybridStrategy.Insts.Arc_swapStrategySealedInnerStrategyTHybridProtectionClause0_Base.load
  {T : Type _} {Cfg : Type _} {Clause0_Base : Type _} (ref_cntRefCntInst :
  arc_swap.ref_cnt.RefCnt T Clause0_Base) (ConfigInst :
  arc_swap.strategy.hybrid.Config Cfg) :
  arc_swap.strategy.hybrid.HybridStrategy Cfg → core.sync.atomic.Atomic
    (MutRawPtr Clause0_Base) (core.sync.atomic.private.Align8 (MutRawPtr
    Clause0_Base)) → Result (arc_swap.strategy.hybrid.HybridProtection T
    Clause0_Base)

/-- Trait implementation: [arc_swap::strategy::hybrid::{impl arc_swap::strategy::sealed::InnerStrategy<T, arc_swap::strategy::hybrid::HybridProtection<T, Clause0_Base>, Clause0_Base> for arc_swap::strategy::hybrid::HybridStrategy<Cfg>}]
    Name pattern: [arc_swap::strategy::sealed::InnerStrategy<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>, @T, arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @Clause0_Base>] -/
@[expose, reducible, rust_trait_impl
  "arc_swap::strategy::sealed::InnerStrategy<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>, @T, arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @Clause0_Base>"]
def
  arc_swap.strategy.hybrid.HybridStrategy.Insts.Arc_swapStrategySealedInnerStrategyTHybridProtectionClause0_Base
  {T : Type _} {Cfg : Type _} {Clause0_Base : Type _} (ref_cntRefCntInst1 :
  arc_swap.ref_cnt.RefCnt T Clause0_Base) (ConfigInst :
  arc_swap.strategy.hybrid.Config Cfg) : arc_swap.strategy.sealed.InnerStrategy
  (arc_swap.strategy.hybrid.HybridStrategy Cfg) T
  (arc_swap.strategy.hybrid.HybridProtection T Clause0_Base) Clause0_Base := {
  ref_cntRefCntInst := ref_cntRefCntInst1
  ProtectedInst :=
    arc_swap.strategy.hybrid.HybridProtection.Insts.Arc_swapStrategySealedProtected
    ref_cntRefCntInst1
  load :=
    arc_swap.strategy.hybrid.HybridStrategy.Insts.Arc_swapStrategySealedInnerStrategyTHybridProtectionClause0_Base.load
    ref_cntRefCntInst1 ConfigInst
  wait_for_readers :=
    arc_swap.strategy.hybrid.HybridStrategy.Insts.Arc_swapStrategySealedInnerStrategyTHybridProtectionClause0_Base.wait_for_readers
    ref_cntRefCntInst1 ConfigInst
}

/-- [arc_swap::strategy::hybrid::{impl arc_swap::strategy::sealed::CaS<T, arc_swap::strategy::hybrid::HybridProtection<T, Clause0_Base>, Clause0_Base, Clause0_Base> for arc_swap::strategy::hybrid::HybridStrategy<Cfg>}::compare_and_swap]:
    Name pattern: [arc_swap::strategy::hybrid::{arc_swap::strategy::sealed::CaS<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>, @T, arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @Clause0_Base, @Clause0_Base>}::compare_and_swap] -/
@[rust_fun
  "arc_swap::strategy::hybrid::{arc_swap::strategy::sealed::CaS<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>, @T, arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @Clause0_Base, @Clause0_Base>}::compare_and_swap"]
opaque
  arc_swap.strategy.hybrid.HybridStrategy.Insts.Arc_swapStrategySealedCaSTHybridProtectionClause0_BaseClause0_Base.compare_and_swap
  {T : Type _} {Cfg : Type _} {C : Type _} {Clause0_Base : Type _}
  (ref_cntRefCntInst : arc_swap.ref_cnt.RefCnt T Clause0_Base) (ConfigInst :
  arc_swap.strategy.hybrid.Config Cfg) (as_rawAsRawInst : arc_swap.as_raw.AsRaw
  C Clause0_Base) :
  arc_swap.strategy.hybrid.HybridStrategy Cfg → core.sync.atomic.Atomic
    (MutRawPtr Clause0_Base) (core.sync.atomic.private.Align8 (MutRawPtr
    Clause0_Base)) → C → T → Result
    (arc_swap.strategy.hybrid.HybridProtection T Clause0_Base)

/-- Trait implementation: [arc_swap::strategy::hybrid::{impl arc_swap::strategy::sealed::CaS<T, arc_swap::strategy::hybrid::HybridProtection<T, Clause0_Base>, Clause0_Base, Clause0_Base> for arc_swap::strategy::hybrid::HybridStrategy<Cfg>}]
    Name pattern: [arc_swap::strategy::sealed::CaS<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>, @T, arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @Clause0_Base, @Clause0_Base>] -/
@[expose, reducible, rust_trait_impl
  "arc_swap::strategy::sealed::CaS<arc_swap::strategy::hybrid::HybridStrategy<@Cfg>, @T, arc_swap::strategy::hybrid::HybridProtection<@T, @Clause0_Base>, @Clause0_Base, @Clause0_Base>"]
def
  arc_swap.strategy.hybrid.HybridStrategy.Insts.Arc_swapStrategySealedCaSTHybridProtectionClause0_BaseClause0_Base
  {T : Type _} {Cfg : Type _} {Clause0_Base : Type _} (ref_cntRefCntInst1 :
  arc_swap.ref_cnt.RefCnt T Clause0_Base) (ConfigInst :
  arc_swap.strategy.hybrid.Config Cfg) : arc_swap.strategy.sealed.CaS
  (arc_swap.strategy.hybrid.HybridStrategy Cfg) T
  (arc_swap.strategy.hybrid.HybridProtection T Clause0_Base) Clause0_Base
  Clause0_Base := {
  InnerStrategyInst :=
    arc_swap.strategy.hybrid.HybridStrategy.Insts.Arc_swapStrategySealedInnerStrategyTHybridProtectionClause0_Base
    ref_cntRefCntInst1 ConfigInst
  ref_cntRefCntInst := ref_cntRefCntInst1
  compare_and_swap := fun {C : Type} (as_rawAsRawInst : arc_swap.as_raw.AsRaw C
    Clause0_Base) =>
    arc_swap.strategy.hybrid.HybridStrategy.Insts.Arc_swapStrategySealedCaSTHybridProtectionClause0_BaseClause0_Base.compare_and_swap
    ref_cntRefCntInst1 ConfigInst as_rawAsRawInst
}

/-- Trait implementation: [arc_swap::strategy::{impl arc_swap::strategy::Strategy<T, Clause1_Protected, Clause1_Clause0_Base, Clause0_Base> for S}]
    Name pattern: [arc_swap::strategy::Strategy<@S, @T, @Clause1_Protected, @Clause1_Clause0_Base, @Clause0_Base>] -/
@[expose, reducible, rust_trait_impl
  "arc_swap::strategy::Strategy<@S, @T, @Clause1_Protected, @Clause1_Clause0_Base, @Clause0_Base>"]
def arc_swap.strategy.Strategy.Blanket {T : Type _} {S : Type _} {Clause0_Base
  : Type _} {Clause1_Protected : Type _} {Clause1_Clause0_Base : Type _}
  (ref_cntRefCntInst1 : arc_swap.ref_cnt.RefCnt T Clause0_Base)
  (sealedInnerStrategyInst1 : arc_swap.strategy.sealed.InnerStrategy S T
  Clause1_Protected Clause1_Clause0_Base) : arc_swap.strategy.Strategy S T
  Clause1_Protected Clause1_Clause0_Base Clause0_Base := {
  sealedInnerStrategyInst := sealedInnerStrategyInst1
  ref_cntRefCntInst := ref_cntRefCntInst1
}

/-- Trait implementation: [arc_swap::strategy::{impl arc_swap::strategy::CaS<T, Clause1_Clause0_Protected, Clause1_Clause0_Clause0_Base, Clause1_Clause1_Base, Clause0_Base> for S}]
    Name pattern: [arc_swap::strategy::CaS<@S, @T, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base, @Clause0_Base>] -/
@[expose, reducible, rust_trait_impl
  "arc_swap::strategy::CaS<@S, @T, @Clause1_Clause0_Protected, @Clause1_Clause0_Clause0_Base, @Clause1_Clause1_Base, @Clause0_Base>"]
def arc_swap.strategy.CaS.Blanket {T : Type _} {S : Type _} {Clause0_Base :
  Type _} {Clause1_Clause0_Protected : Type _} {Clause1_Clause0_Clause0_Base :
  Type _} {Clause1_Clause1_Base : Type _} (ref_cntRefCntInst1 :
  arc_swap.ref_cnt.RefCnt T Clause0_Base) (sealedCaSInst1 :
  arc_swap.strategy.sealed.CaS S T Clause1_Clause0_Protected
  Clause1_Clause0_Clause0_Base Clause1_Clause1_Base) : arc_swap.strategy.CaS S
  T Clause1_Clause0_Protected Clause1_Clause0_Clause0_Base Clause1_Clause1_Base
  Clause0_Base := {
  sealedCaSInst := sealedCaSInst1
  ref_cntRefCntInst := ref_cntRefCntInst1
}

end Aeneas.Std
