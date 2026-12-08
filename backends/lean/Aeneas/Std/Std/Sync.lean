/- `std::sync` and `core::sync::atomic`: a modelling boundary, not a specification.

These types change state through a shared reference: `store`, `fetch_add`, `lock` and
`OnceLock::set` all take `&self`. Extracted code is pure, and Aeneas passes a shared
reference by value, so the change a call makes is not visible to the next call on the same
value. A value model would therefore be unsound. For example, if `Atomic T` were `T`, a
`load` after a `store` would return the old value.

So every type here is opaque, and every operation is an uninterpreted function. Nothing is
claimed about the synchronisation itself: what a lock protects, what an atomic counted, or
whether a `OnceLock` was filled. Those properties stay outside the extraction, as they did
when these were `sorry`.

What the model does not capture, and what a proof must therefore not use:

* **Calls are functions of their arguments.** Two calls on the same handle return the same
  value in the model, because Lean functions are deterministic. Rust promises nothing of the
  kind: a `store` in between, another thread, or a dropped `Arc` can change the result. A
  proof that uses one call's result as an arbitrary value is sound; a proof that relates two
  calls on the same handle ("the second `load` equals the first") is not.
* **No `sorryAx` marks such a proof.** The `sorry` stubs these replace had the same
  determinism, but `#print axioms` showed `sorryAx` on anything that used them. An `opaque`
  declaration adds no axiom, so that warning is gone. This is the reason these are counted
  as their own class (`boundaryModels` in `BoundaryManifest.lean`) rather than as closed.

Each type is a definition that unfolds to an opaque carrier that does not mention its type
parameters, for example `OnceLock T := OnceLockState`. A Rust type can hold itself through
these (`Node` holding `OnceLock<Arc<Node>>`), and Lean's kernel rejects a recursive type that
occurs inside an opaque type constructor. Unfolding to a carrier keeps such types legal. The
cost is that `Mutex T` and `Mutex U` are the same Lean type. That loses typing, not
soundness: no operation says anything about the value inside.

Every type parameter is universe-polymorphic, as the `sorry` stubs these replace were: ferrosa
keeps `Arc<dyn Fn ..>` (a type in `Type (u+1)`) inside `OnceLock<RwLock<Vec<..>>>`.

The one exception is `Debug` for `PoisonError`, modelled like every other `Debug` impl here.

What changes from the `sorry` stubs is that the code around these types elaborates and can
be reasoned about on its own terms, within the limits above.
-/
module
public import Aeneas.Std.Core.Fmt
public import Aeneas.Std.Core.Ops
public import Aeneas.Std.Core.CoreResult
public section

namespace Aeneas.Std

open Result

/-! ## Atomics -/

@[rust_type "core::sync::atomic::Ordering"]
inductive core.sync.atomic.Ordering where
| Relaxed : core.sync.atomic.Ordering
| Release : core.sync.atomic.Ordering
| Acquire : core.sync.atomic.Ordering
| AcqRel : core.sync.atomic.Ordering
| SeqCst : core.sync.atomic.Ordering

/-- The state behind `core::sync::atomic::private::Align1`. It does not mention the type parameters: see the
module note on nested inductives. -/
opaque core.sync.atomic.private.Align1State : Type

@[expose, rust_type "core::sync::atomic::private::Align1" (body := .opaque)]
def core.sync.atomic.private.Align1 (_T : Type _) : Type := core.sync.atomic.private.Align1State

/-- The state behind `core::sync::atomic::private::Align8`. It does not mention the type parameters: see the
module note on nested inductives. -/
opaque core.sync.atomic.private.Align8State : Type

@[expose, rust_type "core::sync::atomic::private::Align8" (body := .opaque)]
def core.sync.atomic.private.Align8 (_T : Type _) : Type := core.sync.atomic.private.Align8State

/-- The state behind `core::sync::atomic::Atomic`. It does not mention the type parameters: see the
module note on nested inductives. -/
opaque core.sync.atomic.AtomicState : Type

@[expose, rust_type "core::sync::atomic::Atomic" (body := .opaque)]
def core.sync.atomic.Atomic (_T : Type _) (_Storage : Type _) : Type := core.sync.atomic.AtomicState

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<bool, core::sync::atomic::private::Align1<u8>>}::new"]
opaque core.sync.atomic.AtomicBoolAlign1U8.new : Bool → Result (core.sync.atomic.Atomic Bool (core.sync.atomic.private.Align1 U8))

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<bool, core::sync::atomic::private::Align1<u8>>}::load"]
opaque core.sync.atomic.AtomicBoolAlign1U8.load :
  (core.sync.atomic.Atomic Bool (core.sync.atomic.private.Align1 U8)) → core.sync.atomic.Ordering → Result Bool

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<bool, core::sync::atomic::private::Align1<u8>>}::store"]
opaque core.sync.atomic.AtomicBoolAlign1U8.store :
  (core.sync.atomic.Atomic Bool (core.sync.atomic.private.Align1 U8)) → Bool → core.sync.atomic.Ordering → Result Unit

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<bool, core::sync::atomic::private::Align1<u8>>}::swap"]
opaque core.sync.atomic.AtomicBoolAlign1U8.swap :
  (core.sync.atomic.Atomic Bool (core.sync.atomic.private.Align1 U8)) → Bool → core.sync.atomic.Ordering → Result Bool

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<u64, core::sync::atomic::private::Align8<u64>>}::new"]
opaque core.sync.atomic.AtomicU64Align8U64.new : U64 → Result (core.sync.atomic.Atomic U64 (core.sync.atomic.private.Align8 U64))

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<u64, core::sync::atomic::private::Align8<u64>>}::load"]
opaque core.sync.atomic.AtomicU64Align8U64.load :
  (core.sync.atomic.Atomic U64 (core.sync.atomic.private.Align8 U64)) → core.sync.atomic.Ordering → Result U64

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<u64, core::sync::atomic::private::Align8<u64>>}::store"]
opaque core.sync.atomic.AtomicU64Align8U64.store :
  (core.sync.atomic.Atomic U64 (core.sync.atomic.private.Align8 U64)) → U64 → core.sync.atomic.Ordering → Result Unit

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<u64, core::sync::atomic::private::Align8<u64>>}::swap"]
opaque core.sync.atomic.AtomicU64Align8U64.swap :
  (core.sync.atomic.Atomic U64 (core.sync.atomic.private.Align8 U64)) → U64 → core.sync.atomic.Ordering → Result U64

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<u64, core::sync::atomic::private::Align8<u64>>}::fetch_add"]
opaque core.sync.atomic.AtomicU64Align8U64.fetch_add :
  (core.sync.atomic.Atomic U64 (core.sync.atomic.private.Align8 U64)) → U64 → core.sync.atomic.Ordering → Result U64

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<u64, core::sync::atomic::private::Align8<u64>>}::fetch_sub"]
opaque core.sync.atomic.AtomicU64Align8U64.fetch_sub :
  (core.sync.atomic.Atomic U64 (core.sync.atomic.private.Align8 U64)) → U64 → core.sync.atomic.Ordering → Result U64

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<usize, core::sync::atomic::private::Align8<usize>>}::new"]
opaque core.sync.atomic.AtomicUsizeAlign8Usize.new :
  Usize → Result (core.sync.atomic.Atomic Usize (core.sync.atomic.private.Align8 Usize))

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<usize, core::sync::atomic::private::Align8<usize>>}::load"]
opaque core.sync.atomic.AtomicUsizeAlign8Usize.load :
  (core.sync.atomic.Atomic Usize (core.sync.atomic.private.Align8 Usize)) → core.sync.atomic.Ordering → Result Usize

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<usize, core::sync::atomic::private::Align8<usize>>}::store"]
opaque core.sync.atomic.AtomicUsizeAlign8Usize.store :
  (core.sync.atomic.Atomic Usize (core.sync.atomic.private.Align8 Usize)) → Usize → core.sync.atomic.Ordering → Result Unit

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<usize, core::sync::atomic::private::Align8<usize>>}::swap"]
opaque core.sync.atomic.AtomicUsizeAlign8Usize.swap :
  (core.sync.atomic.Atomic Usize (core.sync.atomic.private.Align8 Usize)) → Usize → core.sync.atomic.Ordering → Result Usize

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<usize, core::sync::atomic::private::Align8<usize>>}::fetch_add"]
opaque core.sync.atomic.AtomicUsizeAlign8Usize.fetch_add :
  (core.sync.atomic.Atomic Usize (core.sync.atomic.private.Align8 Usize)) → Usize → core.sync.atomic.Ordering → Result Usize

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<usize, core::sync::atomic::private::Align8<usize>>}::fetch_sub"]
opaque core.sync.atomic.AtomicUsizeAlign8Usize.fetch_sub :
  (core.sync.atomic.Atomic Usize (core.sync.atomic.private.Align8 Usize)) → Usize → core.sync.atomic.Ordering → Result Usize

/-! ## Locks -/

/-- The state behind `std::sync::poison::PoisonError`. It does not mention the type parameters: see the
module note on nested inductives. -/
opaque std.sync.poison.PoisonErrorState : Type

@[expose, rust_type "std::sync::poison::PoisonError" (body := .opaque)]
def std.sync.poison.PoisonError (_T : Type _) : Type := std.sync.poison.PoisonErrorState

/-- The state behind `std::sync::poison::mutex::Mutex`. It does not mention the type parameters: see the
module note on nested inductives. -/
opaque std.sync.poison.mutex.MutexState : Type

@[expose, rust_type "std::sync::poison::mutex::Mutex" (body := .opaque)]
def std.sync.poison.mutex.Mutex (_T : Type _) : Type := std.sync.poison.mutex.MutexState

/-- The state behind `std::sync::poison::mutex::MutexGuard`. It does not mention the type parameters: see the
module note on nested inductives. -/
opaque std.sync.poison.mutex.MutexGuardState : Type

@[expose, rust_type "std::sync::poison::mutex::MutexGuard" (body := .opaque)]
def std.sync.poison.mutex.MutexGuard (_T : Type _) : Type := std.sync.poison.mutex.MutexGuardState

@[rust_fun "std::sync::poison::mutex::{std::sync::poison::mutex::Mutex<@T>}::new"]
opaque std.sync.poison.mutex.Mutex.new {T : Type _} : T → Result (std.sync.poison.mutex.Mutex T)

@[rust_fun "std::sync::poison::mutex::{std::sync::poison::mutex::Mutex<@T>}::lock"]
opaque std.sync.poison.mutex.Mutex.lock {T : Type _} :
  std.sync.poison.mutex.Mutex T → Result (core.result.Result
    (std.sync.poison.mutex.MutexGuard T)
    (std.sync.poison.PoisonError (std.sync.poison.mutex.MutexGuard T)))

@[rust_fun
  "std::sync::poison::mutex::{core::ops::deref::Deref<std::sync::poison::mutex::MutexGuard<'0, @T>, @T>}::deref"]
opaque std.sync.poison.mutex.MutexGuard.Insts.CoreOpsDerefDeref.deref {T : Type _} :
  std.sync.poison.mutex.MutexGuard T → Result T

@[rust_fun
  "std::sync::poison::mutex::{core::ops::deref::DerefMut<std::sync::poison::mutex::MutexGuard<'0, @T>, @T>}::deref_mut"]
opaque std.sync.poison.mutex.MutexGuard.Insts.CoreOpsDerefDerefMut.deref_mut {T : Type _} :
  std.sync.poison.mutex.MutexGuard T →
    Result (T × (T → std.sync.poison.mutex.MutexGuard T))

/-- The state behind `std::sync::poison::rwlock::RwLock`. It does not mention the type parameters: see the
module note on nested inductives. -/
opaque std.sync.poison.rwlock.RwLockState : Type

@[expose, rust_type "std::sync::poison::rwlock::RwLock" (body := .opaque)]
def std.sync.poison.rwlock.RwLock (_T : Type _) : Type := std.sync.poison.rwlock.RwLockState

/-- The state behind `std::sync::poison::rwlock::RwLockReadGuard`. It does not mention the type parameters: see the
module note on nested inductives. -/
opaque std.sync.poison.rwlock.RwLockReadGuardState : Type

@[expose, rust_type "std::sync::poison::rwlock::RwLockReadGuard" (body := .opaque)]
def std.sync.poison.rwlock.RwLockReadGuard (_T : Type _) : Type := std.sync.poison.rwlock.RwLockReadGuardState

/-- The state behind `std::sync::poison::rwlock::RwLockWriteGuard`. It does not mention the type parameters: see the
module note on nested inductives. -/
opaque std.sync.poison.rwlock.RwLockWriteGuardState : Type

@[expose, rust_type "std::sync::poison::rwlock::RwLockWriteGuard" (body := .opaque)]
def std.sync.poison.rwlock.RwLockWriteGuard (_T : Type _) : Type := std.sync.poison.rwlock.RwLockWriteGuardState

@[rust_fun "std::sync::poison::rwlock::{std::sync::poison::rwlock::RwLock<@T>}::new"]
opaque std.sync.poison.rwlock.RwLock.new {T : Type _} :
  T → Result (std.sync.poison.rwlock.RwLock T)

@[rust_fun "std::sync::poison::rwlock::{std::sync::poison::rwlock::RwLock<@T>}::read"]
opaque std.sync.poison.rwlock.RwLock.read {T : Type _} :
  std.sync.poison.rwlock.RwLock T → Result (core.result.Result
    (std.sync.poison.rwlock.RwLockReadGuard T)
    (std.sync.poison.PoisonError (std.sync.poison.rwlock.RwLockReadGuard T)))

@[rust_fun "std::sync::poison::rwlock::{std::sync::poison::rwlock::RwLock<@T>}::write"]
opaque std.sync.poison.rwlock.RwLock.write {T : Type _} :
  std.sync.poison.rwlock.RwLock T → Result (core.result.Result
    (std.sync.poison.rwlock.RwLockWriteGuard T)
    (std.sync.poison.PoisonError (std.sync.poison.rwlock.RwLockWriteGuard T)))

@[rust_fun
  "std::sync::poison::rwlock::{core::ops::deref::Deref<std::sync::poison::rwlock::RwLockReadGuard<'0, @T>, @T>}::deref"]
opaque std.sync.poison.rwlock.RwLockReadGuard.Insts.CoreOpsDerefDeref.deref {T : Type _} :
  std.sync.poison.rwlock.RwLockReadGuard T → Result T

@[rust_fun
  "std::sync::poison::rwlock::{core::ops::deref::DerefMut<std::sync::poison::rwlock::RwLockWriteGuard<'0, @T>, @T>}::deref_mut"]
opaque std.sync.poison.rwlock.RwLockWriteGuard.Insts.CoreOpsDerefDerefMut.deref_mut {T : Type _} :
  std.sync.poison.rwlock.RwLockWriteGuard T →
    Result (T × (T → std.sync.poison.rwlock.RwLockWriteGuard T))

/-- `{:?}` on a poisoned lock. Like every `Debug` impl in this library, the formatter is
passed through and the call succeeds: formatted text is not modelled. -/
@[expose, rust_fun "std::sync::poison::{core::fmt::Debug<std::sync::poison::PoisonError<@T>>}::fmt"]
def std.sync.poison.PoisonError.Insts.CoreFmtDebug.fmt {T : Type _} (_ : std.sync.poison.PoisonError T)
  (fmt : core.fmt.Formatter) :
  Result (core.result.Result Unit core.fmt.Error × core.fmt.Formatter) :=
  .ok (.Ok (), fmt)

/-- Trait instance -/
@[expose, reducible, rust_trait_impl "core::fmt::Debug<std::sync::poison::PoisonError<@T>>"]
def std.sync.poison.PoisonError.Insts.CoreFmtDebug (T : Type _) : core.fmt.Debug (std.sync.poison.PoisonError T) := {
  fmt := std.sync.poison.PoisonError.Insts.CoreFmtDebug.fmt
}

/-! ## OnceLock -/

/-- The state behind `std::sync::once_lock::OnceLock`. It does not mention the type parameters: see the
module note on nested inductives. -/
opaque std.sync.once_lock.OnceLockState : Type

@[expose, rust_type "std::sync::once_lock::OnceLock" (body := .opaque)]
def std.sync.once_lock.OnceLock (_T : Type _) : Type := std.sync.once_lock.OnceLockState

@[rust_fun "std::sync::once_lock::{std::sync::once_lock::OnceLock<@T>}::new"]
opaque std.sync.once_lock.OnceLock.new (T : Type _) : Result (std.sync.once_lock.OnceLock T)

@[rust_fun "std::sync::once_lock::{std::sync::once_lock::OnceLock<@T>}::get"]
opaque std.sync.once_lock.OnceLock.get {T : Type _} :
  std.sync.once_lock.OnceLock T → Result (Option T)

@[rust_fun "std::sync::once_lock::{std::sync::once_lock::OnceLock<@T>}::set"]
opaque std.sync.once_lock.OnceLock.set {T : Type _} :
  std.sync.once_lock.OnceLock T → T → Result (core.result.Result Unit T)

/-- Opaque even though `get` is visible: another thread can fill the lock between a `get`
that saw it empty and this call, so `get_or_init` may return a value `f` never produced. -/
@[rust_fun "std::sync::once_lock::{std::sync::once_lock::OnceLock<@T>}::get_or_init"]
opaque std.sync.once_lock.OnceLock.get_or_init {T : Type _} {F : Type _}
  (fnOnceInst : core.ops.function.FnOnce F Unit T) :
  std.sync.once_lock.OnceLock T → F → Result T

end Aeneas.Std
