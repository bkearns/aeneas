/- Boundary models: Rust items this library models as opaque on purpose, and the check that
keeps the list honest at `lake build Aeneas`.

A boundary model is sound and claims nothing: every operation is an uninterpreted function and
every type unfolds to an opaque carrier. Downstream gap reports (ferrosa's
`scripts/lean_gap_report.py`) read `boundaryModels` below, as the string literals between its
brackets, and count these as their own class, never as a closed `sorry`.

The list lives in this Lean file, not in a text file beside it, so that editing it rebuilds
this module: lake tracks neither `IO.FS.readFile` nor `include_str`, and a check that does not
re-run when its input changes checks nothing. A
name that does not exist would never be counted, and a name that is really a value model would
be counted as claiming nothing when it does claim something. Both fail the build here.

A name passes when it is
* an `opaque` or an `axiom` (an uninterpreted operation), or
* a definition whose body, under its binders, is an `opaque` carrier (a boundary type such as
  `OnceLock T := OnceLockState`).
-/
module
public import Aeneas.Std.Std.Sync
public meta import Lean
public section

namespace Aeneas.Std.BoundaryManifest

open Lean Elab Command

/-- `none` when `n` is a boundary model in `env`, otherwise why it is not. -/
meta def check (env : Environment) (n : Name) : Option String :=
  -- Listed as extracted code writes them, which opens `Aeneas.Std`.
  match env.find? (`Aeneas.Std ++ n) with
  | none => some s!"{n}: no such declaration"
  | some (.opaqueInfo _) => none
  | some (.axiomInfo _) => none
  | some (.defnInfo d) =>
    match d.value.getLambdaBody.getAppFn with
    | .const c _ =>
      match env.find? c with
      | some (.opaqueInfo _) => none
      | some (.axiomInfo _) => none
      | _ => some s!"{n}: a definition whose body is {c}, which is not opaque"
    | _ => some s!"{n}: a definition with a body, so a value model"
  | some _ => some s!"{n}: not an opaque, an axiom or a carrier definition"

/-- Names as extracted code writes them, which opens `Aeneas.Std`. One entry per boundary
type or operation; carriers (`…State`) are not listed. -/
meta def boundaryModels : List String := [
  -- std::sync and core::sync::atomic (Aeneas/Std/Std/Sync.lean)
  "core.sync.atomic.private.Align1",
  "core.sync.atomic.private.Align8",
  "core.sync.atomic.Atomic",
  "core.sync.atomic.AtomicBoolAlign1U8.new",
  "core.sync.atomic.AtomicBoolAlign1U8.load",
  "core.sync.atomic.AtomicBoolAlign1U8.store",
  "core.sync.atomic.AtomicBoolAlign1U8.swap",
  "core.sync.atomic.AtomicU64Align8U64.new",
  "core.sync.atomic.AtomicU64Align8U64.load",
  "core.sync.atomic.AtomicU64Align8U64.store",
  "core.sync.atomic.AtomicU64Align8U64.swap",
  "core.sync.atomic.AtomicU64Align8U64.fetch_add",
  "core.sync.atomic.AtomicU64Align8U64.fetch_sub",
  "core.sync.atomic.AtomicUsizeAlign8Usize.new",
  "core.sync.atomic.AtomicUsizeAlign8Usize.load",
  "core.sync.atomic.AtomicUsizeAlign8Usize.store",
  "core.sync.atomic.AtomicUsizeAlign8Usize.swap",
  "core.sync.atomic.AtomicUsizeAlign8Usize.fetch_add",
  "core.sync.atomic.AtomicUsizeAlign8Usize.fetch_sub",
  "std.sync.poison.PoisonError",
  "std.sync.poison.mutex.Mutex",
  "std.sync.poison.mutex.MutexGuard",
  "std.sync.poison.mutex.Mutex.new",
  "std.sync.poison.mutex.Mutex.lock",
  "std.sync.poison.mutex.MutexGuard.deref",
  "std.sync.poison.mutex.MutexGuard.deref_mut",
  "std.sync.poison.rwlock.RwLock",
  "std.sync.poison.rwlock.RwLockReadGuard",
  "std.sync.poison.rwlock.RwLockWriteGuard",
  "std.sync.poison.rwlock.RwLock.new",
  "std.sync.poison.rwlock.RwLock.read",
  "std.sync.poison.rwlock.RwLock.write",
  "std.sync.poison.rwlock.RwLockReadGuard.deref",
  "std.sync.poison.rwlock.RwLockWriteGuard.deref_mut",
  "std.sync.once_lock.OnceLock",
  "std.sync.once_lock.OnceLock.new",
  "std.sync.once_lock.OnceLock.get",
  "std.sync.once_lock.OnceLock.set",
  "std.sync.once_lock.OnceLock.get_or_init"
]

run_cmd do
  let env ← getEnv
  let listed := boundaryModels.map String.toName
  if listed.isEmpty then
    throwError "boundaryModels lists nothing"
  let bad := listed.filterMap (check env)
  unless bad.isEmpty do
    throwError m!"boundaryModels is out of step with the library:\n{"\n".intercalate bad}"

end Aeneas.Std.BoundaryManifest
