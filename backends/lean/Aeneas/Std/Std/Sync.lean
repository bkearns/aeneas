/- `std::sync` and `core::sync::atomic`: a modelling boundary, not a specification.

These types change state through a shared reference: `store`, `fetch_add`, `lock` and
`OnceLock::set` all take `&self`. Extracted code is pure, and Aeneas passes a shared
reference by value, so the change a call makes is not visible to the next call on the same
value. A value model would therefore be unsound. For example, if `Atomic T` were `T`, a
`load` after a `store` would return the old value.

So every type here is opaque, and every operation is an uninterpreted function. A proof about
a caller has to hold for every value these operations could return. That is sound, and it
proves nothing about the synchronisation itself: what a lock protects, what an atomic
counted, or whether a `OnceLock` was filled. Those properties stay outside the extraction,
as they did when these were `sorry`.

The one exception is `Debug` for `PoisonError`, modelled like every other `Debug` impl here. What changes is that the code around them elaborates
and can be reasoned about on its own terms.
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

@[rust_type "core::sync::atomic::private::Align1"]
noncomputable opaque core.sync.atomic.private.Align1 (T : Type) : Type

@[rust_type "core::sync::atomic::private::Align8"]
noncomputable opaque core.sync.atomic.private.Align8 (T : Type) : Type

@[rust_type "core::sync::atomic::Atomic"]
noncomputable opaque core.sync.atomic.Atomic (T : Type) (Storage : Type) : Type

/-- `Atomic<bool>`. -/
abbrev core.sync.atomic.AtomicBoolModel :=
  core.sync.atomic.Atomic Bool (core.sync.atomic.private.Align1 U8)

/-- `Atomic<u64>`. -/
abbrev core.sync.atomic.AtomicU64Model :=
  core.sync.atomic.Atomic U64 (core.sync.atomic.private.Align8 U64)

/-- `Atomic<usize>`. -/
abbrev core.sync.atomic.AtomicUsizeModel :=
  core.sync.atomic.Atomic Usize (core.sync.atomic.private.Align8 Usize)

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<bool, core::sync::atomic::private::Align1<u8>>}::new"]
opaque core.sync.atomic.AtomicBoolAlign1U8.new : Bool → Result core.sync.atomic.AtomicBoolModel

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<bool, core::sync::atomic::private::Align1<u8>>}::load"]
opaque core.sync.atomic.AtomicBoolAlign1U8.load :
  core.sync.atomic.AtomicBoolModel → core.sync.atomic.Ordering → Result Bool

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<bool, core::sync::atomic::private::Align1<u8>>}::store"]
opaque core.sync.atomic.AtomicBoolAlign1U8.store :
  core.sync.atomic.AtomicBoolModel → Bool → core.sync.atomic.Ordering → Result Unit

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<bool, core::sync::atomic::private::Align1<u8>>}::swap"]
opaque core.sync.atomic.AtomicBoolAlign1U8.swap :
  core.sync.atomic.AtomicBoolModel → Bool → core.sync.atomic.Ordering → Result Bool

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<u64, core::sync::atomic::private::Align8<u64>>}::new"]
opaque core.sync.atomic.AtomicU64Align8U64.new : U64 → Result core.sync.atomic.AtomicU64Model

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<u64, core::sync::atomic::private::Align8<u64>>}::load"]
opaque core.sync.atomic.AtomicU64Align8U64.load :
  core.sync.atomic.AtomicU64Model → core.sync.atomic.Ordering → Result U64

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<u64, core::sync::atomic::private::Align8<u64>>}::store"]
opaque core.sync.atomic.AtomicU64Align8U64.store :
  core.sync.atomic.AtomicU64Model → U64 → core.sync.atomic.Ordering → Result Unit

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<u64, core::sync::atomic::private::Align8<u64>>}::swap"]
opaque core.sync.atomic.AtomicU64Align8U64.swap :
  core.sync.atomic.AtomicU64Model → U64 → core.sync.atomic.Ordering → Result U64

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<u64, core::sync::atomic::private::Align8<u64>>}::fetch_add"]
opaque core.sync.atomic.AtomicU64Align8U64.fetch_add :
  core.sync.atomic.AtomicU64Model → U64 → core.sync.atomic.Ordering → Result U64

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<u64, core::sync::atomic::private::Align8<u64>>}::fetch_sub"]
opaque core.sync.atomic.AtomicU64Align8U64.fetch_sub :
  core.sync.atomic.AtomicU64Model → U64 → core.sync.atomic.Ordering → Result U64

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<usize, core::sync::atomic::private::Align8<usize>>}::new"]
opaque core.sync.atomic.AtomicUsizeAlign8Usize.new :
  Usize → Result core.sync.atomic.AtomicUsizeModel

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<usize, core::sync::atomic::private::Align8<usize>>}::load"]
opaque core.sync.atomic.AtomicUsizeAlign8Usize.load :
  core.sync.atomic.AtomicUsizeModel → core.sync.atomic.Ordering → Result Usize

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<usize, core::sync::atomic::private::Align8<usize>>}::store"]
opaque core.sync.atomic.AtomicUsizeAlign8Usize.store :
  core.sync.atomic.AtomicUsizeModel → Usize → core.sync.atomic.Ordering → Result Unit

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<usize, core::sync::atomic::private::Align8<usize>>}::swap"]
opaque core.sync.atomic.AtomicUsizeAlign8Usize.swap :
  core.sync.atomic.AtomicUsizeModel → Usize → core.sync.atomic.Ordering → Result Usize

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<usize, core::sync::atomic::private::Align8<usize>>}::fetch_add"]
opaque core.sync.atomic.AtomicUsizeAlign8Usize.fetch_add :
  core.sync.atomic.AtomicUsizeModel → Usize → core.sync.atomic.Ordering → Result Usize

@[rust_fun
  "core::sync::atomic::{core::sync::atomic::Atomic<usize, core::sync::atomic::private::Align8<usize>>}::fetch_sub"]
opaque core.sync.atomic.AtomicUsizeAlign8Usize.fetch_sub :
  core.sync.atomic.AtomicUsizeModel → Usize → core.sync.atomic.Ordering → Result Usize

/-! ## Locks -/

@[rust_type "std::sync::poison::PoisonError"]
noncomputable opaque std.sync.poison.PoisonError (T : Type) : Type

@[rust_type "std::sync::poison::mutex::Mutex"]
noncomputable opaque std.sync.poison.mutex.Mutex (T : Type) : Type

@[rust_type "std::sync::poison::mutex::MutexGuard"]
noncomputable opaque std.sync.poison.mutex.MutexGuard (T : Type) : Type

@[rust_fun "std::sync::poison::mutex::{std::sync::poison::mutex::Mutex<@T>}::new"]
opaque std.sync.poison.mutex.Mutex.new {T : Type} : T → Result (std.sync.poison.mutex.Mutex T)

@[rust_fun "std::sync::poison::mutex::{std::sync::poison::mutex::Mutex<@T>}::lock"]
opaque std.sync.poison.mutex.Mutex.lock {T : Type} :
  std.sync.poison.mutex.Mutex T → Result (core.result.Result
    (std.sync.poison.mutex.MutexGuard T)
    (std.sync.poison.PoisonError (std.sync.poison.mutex.MutexGuard T)))

@[rust_fun
  "std::sync::poison::mutex::{core::ops::deref::Deref<std::sync::poison::mutex::MutexGuard<'0, @T>, @T>}::deref"]
opaque std.sync.poison.mutex.MutexGuard.deref {T : Type} :
  std.sync.poison.mutex.MutexGuard T → Result T

@[rust_fun
  "std::sync::poison::mutex::{core::ops::deref::DerefMut<std::sync::poison::mutex::MutexGuard<'0, @T>, @T>}::deref_mut"]
opaque std.sync.poison.mutex.MutexGuard.deref_mut {T : Type} :
  std.sync.poison.mutex.MutexGuard T →
    Result (T × (T → std.sync.poison.mutex.MutexGuard T))

@[rust_type "std::sync::poison::rwlock::RwLock"]
noncomputable opaque std.sync.poison.rwlock.RwLock (T : Type) : Type

@[rust_type "std::sync::poison::rwlock::RwLockReadGuard"]
noncomputable opaque std.sync.poison.rwlock.RwLockReadGuard (T : Type) : Type

@[rust_type "std::sync::poison::rwlock::RwLockWriteGuard"]
noncomputable opaque std.sync.poison.rwlock.RwLockWriteGuard (T : Type) : Type

@[rust_fun "std::sync::poison::rwlock::{std::sync::poison::rwlock::RwLock<@T>}::new"]
opaque std.sync.poison.rwlock.RwLock.new {T : Type} :
  T → Result (std.sync.poison.rwlock.RwLock T)

@[rust_fun "std::sync::poison::rwlock::{std::sync::poison::rwlock::RwLock<@T>}::read"]
opaque std.sync.poison.rwlock.RwLock.read {T : Type} :
  std.sync.poison.rwlock.RwLock T → Result (core.result.Result
    (std.sync.poison.rwlock.RwLockReadGuard T)
    (std.sync.poison.PoisonError (std.sync.poison.rwlock.RwLockReadGuard T)))

@[rust_fun "std::sync::poison::rwlock::{std::sync::poison::rwlock::RwLock<@T>}::write"]
opaque std.sync.poison.rwlock.RwLock.write {T : Type} :
  std.sync.poison.rwlock.RwLock T → Result (core.result.Result
    (std.sync.poison.rwlock.RwLockWriteGuard T)
    (std.sync.poison.PoisonError (std.sync.poison.rwlock.RwLockWriteGuard T)))

@[rust_fun
  "std::sync::poison::rwlock::{core::ops::deref::Deref<std::sync::poison::rwlock::RwLockReadGuard<'0, @T>, @T>}::deref"]
opaque std.sync.poison.rwlock.RwLockReadGuard.deref {T : Type} :
  std.sync.poison.rwlock.RwLockReadGuard T → Result T

@[rust_fun
  "std::sync::poison::rwlock::{core::ops::deref::DerefMut<std::sync::poison::rwlock::RwLockWriteGuard<'0, @T>, @T>}::deref_mut"]
opaque std.sync.poison.rwlock.RwLockWriteGuard.deref_mut {T : Type} :
  std.sync.poison.rwlock.RwLockWriteGuard T →
    Result (T × (T → std.sync.poison.rwlock.RwLockWriteGuard T))

/-- `{:?}` on a poisoned lock. Like every `Debug` impl in this library, the formatter is
passed through and the call succeeds: formatted text is not modelled. -/
@[expose, rust_fun "std::sync::poison::{core::fmt::Debug<std::sync::poison::PoisonError<@T>>}::fmt"]
def std.sync.poison.PoisonError.fmt {T : Type} (_ : std.sync.poison.PoisonError T)
  (fmt : core.fmt.Formatter) :
  Result (core.result.Result Unit core.fmt.Error × core.fmt.Formatter) :=
  .ok (.Ok (), fmt)

/-- Trait instance -/
@[expose, reducible, rust_trait_impl "core::fmt::Debug<std::sync::poison::PoisonError<@T>>"]
def core.fmt.DebugPoisonError (T : Type) : core.fmt.Debug (std.sync.poison.PoisonError T) := {
  fmt := std.sync.poison.PoisonError.fmt
}

/-! ## OnceLock -/

@[rust_type "std::sync::once_lock::OnceLock"]
noncomputable opaque std.sync.once_lock.OnceLock (T : Type) : Type

@[rust_fun "std::sync::once_lock::{std::sync::once_lock::OnceLock<@T>}::new"]
opaque std.sync.once_lock.OnceLock.new (T : Type) : Result (std.sync.once_lock.OnceLock T)

@[rust_fun "std::sync::once_lock::{std::sync::once_lock::OnceLock<@T>}::get"]
opaque std.sync.once_lock.OnceLock.get {T : Type} :
  std.sync.once_lock.OnceLock T → Result (Option T)

@[rust_fun "std::sync::once_lock::{std::sync::once_lock::OnceLock<@T>}::set"]
opaque std.sync.once_lock.OnceLock.set {T : Type} :
  std.sync.once_lock.OnceLock T → T → Result (core.result.Result Unit T)

/-- Opaque even though `get` is visible: another thread can fill the lock between a `get`
that saw it empty and this call, so `get_or_init` may return a value `f` never produced. -/
@[rust_fun "std::sync::once_lock::{std::sync::once_lock::OnceLock<@T>}::get_or_init"]
opaque std.sync.once_lock.OnceLock.get_or_init {T F : Type}
  (fnOnceInst : core.ops.function.FnOnce F Unit T) :
  std.sync.once_lock.OnceLock T → F → Result T

end Aeneas.Std
