/- Boundary models: Rust items this library models as opaque on purpose, and the check that
keeps the list honest at `lake build Aeneas`.

A boundary model is sound and claims nothing: every operation is an uninterpreted function and
every type unfolds to an opaque carrier. Downstream gap reports (ferrosa's
`scripts/lean_gap_report.py`) read `boundaryModels` below and count these as their own class,
never as a closed `sorry`.

Each entry is a name and the boundary models its type mentions. `Mutex.lock` returns a
`PoisonError`, so an extraction that calls `lock` uses `PoisonError` too, though it never writes
the name: the gap report follows these edges to count it. The edges are computed here from each
declaration's type, and a listed set that differs fails the build, so they cannot drift.

The list lives in this Lean file, not in a text file beside it, so that editing it rebuilds
this module: lake tracks neither `IO.FS.readFile` nor `include_str`, and a check that does not
re-run when its input changes checks nothing. A name that does not exist would never be counted, and a name that is really a value model would
be counted as claiming nothing when it does claim something. Both fail the build here.

A name passes when it is
* an `opaque` or an `axiom` (an uninterpreted operation), or
* a definition whose body, under its binders, is an `opaque` carrier (a boundary type such as
  `OnceLock T := OnceLockState`).
-/
module
public import Aeneas.Std.Std.Sync
public import Aeneas.Std.Std.ArcSwap
public meta import Lean
public section

namespace Aeneas.Std.BoundaryManifest

open Lean Elab Command

/-- A listed name as the library declares it: extracted code opens `Aeneas.Std`. -/
meta def full (n : Name) : Name := `Aeneas.Std ++ n

/-- `none` when `n` is a boundary model in `env`, otherwise why it is not. -/
meta def check (env : Environment) (n : Name) : Option String :=
  match env.find? (full n) with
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

/-- The other listed boundary models that `n`'s type mentions, sorted. -/
meta def mentions (env : Environment) (listed : List Name) (n : Name) : List String :=
  match env.find? (full n) with
  | none => []
  | some info =>
    let used := info.type.getUsedConstants
    let hits := listed.filter fun m => m != n && used.contains (full m)
    (hits.map toString).toArray.qsort (· < ·) |>.toList

/-- `none` when the listed edges of `n` are the ones its type has. -/
meta def checkEdges (env : Environment) (listed : List Name) (n : Name) (deps : List String) :
    Option String :=
  let want := mentions env listed n
  let have_ := deps.toArray.qsort (· < ·) |>.toList
  if want == have_ then none else some s!"{n}: its type mentions {want}, listed {have_}"

/-- Names as extracted code writes them (it opens `Aeneas.Std`), each with the boundary models
its type mentions. One entry per boundary type or operation; carriers (`…State`) are not
listed. -/
meta def boundaryModels : List (String × List String) := [
  -- std::sync and core::sync::atomic (Aeneas/Std/Std/Sync.lean)
  ("core.sync.atomic.private.Align1", []),
  ("core.sync.atomic.private.Align8", []),
  ("core.sync.atomic.Atomic", []),
  ("core.sync.atomic.AtomicBoolAlign1U8.new",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align1"]),
  ("core.sync.atomic.AtomicBoolAlign1U8.load",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align1"]),
  ("core.sync.atomic.AtomicBoolAlign1U8.store",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align1"]),
  ("core.sync.atomic.AtomicBoolAlign1U8.swap",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align1"]),
  ("core.sync.atomic.AtomicU64Align8U64.new",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("core.sync.atomic.AtomicU64Align8U64.load",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("core.sync.atomic.AtomicU64Align8U64.store",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("core.sync.atomic.AtomicU64Align8U64.swap",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("core.sync.atomic.AtomicU64Align8U64.fetch_add",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("core.sync.atomic.AtomicU64Align8U64.fetch_sub",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("core.sync.atomic.AtomicUsizeAlign8Usize.new",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("core.sync.atomic.AtomicUsizeAlign8Usize.load",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("core.sync.atomic.AtomicUsizeAlign8Usize.store",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("core.sync.atomic.AtomicUsizeAlign8Usize.swap",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("core.sync.atomic.AtomicUsizeAlign8Usize.fetch_add",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("core.sync.atomic.AtomicUsizeAlign8Usize.fetch_sub",
    ["core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("std.sync.poison.PoisonError", []),
  ("std.sync.poison.mutex.Mutex", []),
  ("std.sync.poison.mutex.MutexGuard", []),
  ("std.sync.poison.mutex.Mutex.new", ["std.sync.poison.mutex.Mutex"]),
  ("std.sync.poison.mutex.Mutex.lock",
    ["std.sync.poison.PoisonError",
     "std.sync.poison.mutex.Mutex",
     "std.sync.poison.mutex.MutexGuard"]),
  ("std.sync.poison.mutex.MutexGuard.Insts.CoreOpsDerefDeref.deref",
    ["std.sync.poison.mutex.MutexGuard"]),
  ("std.sync.poison.mutex.MutexGuard.Insts.CoreOpsDerefDerefMut.deref_mut",
    ["std.sync.poison.mutex.MutexGuard"]),
  ("std.sync.poison.rwlock.RwLock", []),
  ("std.sync.poison.rwlock.RwLockReadGuard", []),
  ("std.sync.poison.rwlock.RwLockWriteGuard", []),
  ("std.sync.poison.rwlock.RwLock.new", ["std.sync.poison.rwlock.RwLock"]),
  ("std.sync.poison.rwlock.RwLock.read",
    ["std.sync.poison.PoisonError",
     "std.sync.poison.rwlock.RwLock",
     "std.sync.poison.rwlock.RwLockReadGuard"]),
  ("std.sync.poison.rwlock.RwLock.write",
    ["std.sync.poison.PoisonError",
     "std.sync.poison.rwlock.RwLock",
     "std.sync.poison.rwlock.RwLockWriteGuard"]),
  ("std.sync.poison.rwlock.RwLockReadGuard.Insts.CoreOpsDerefDeref.deref",
    ["std.sync.poison.rwlock.RwLockReadGuard"]),
  ("std.sync.poison.rwlock.RwLockWriteGuard.Insts.CoreOpsDerefDerefMut.deref_mut",
    ["std.sync.poison.rwlock.RwLockWriteGuard"]),
  ("std.sync.once_lock.OnceLock", []),
  ("std.sync.once_lock.OnceLock.new", ["std.sync.once_lock.OnceLock"]),
  ("std.sync.once_lock.OnceLock.get", ["std.sync.once_lock.OnceLock"]),
  ("std.sync.once_lock.OnceLock.set", ["std.sync.once_lock.OnceLock"]),
  ("std.sync.once_lock.OnceLock.get_or_init", ["std.sync.once_lock.OnceLock"]),
  -- arc_swap (Std/ArcSwap.lean)
  ("arc_swap.Guard", []),
  ("arc_swap.ArcSwapAny", []),
  ("arc_swap.strategy.hybrid.HybridProtection", []),
  ("arc_swap.strategy.hybrid.HybridStrategy", []),
  ("Shared0T.Insts.Arc_swapAs_rawAsRaw.as_raw", []),
  ("arc_swap.Guard.Insts.CoreOpsDerefDeref.deref", ["arc_swap.Guard"]),
  ("arc_swap.ArcSwapAny.Insts.CoreConvertFrom.from", ["arc_swap.ArcSwapAny"]),
  ("arc_swap.ArcSwapAny.load_full", ["arc_swap.ArcSwapAny"]),
  ("arc_swap.ArcSwapAny.load", ["arc_swap.ArcSwapAny", "arc_swap.Guard"]),
  ("arc_swap.ArcSwapAny.store", ["arc_swap.ArcSwapAny"]),
  ("arc_swap.ArcSwapAny.swap", ["arc_swap.ArcSwapAny"]),
  ("arc_swap.ArcSwapAny.compare_and_swap", ["arc_swap.ArcSwapAny", "arc_swap.Guard"]),
  ("arc_swap.ArcSwapAnyArcSTClause0_Clause0_ProtectedClause0_Clause0_Clause0_BaseClause0_Clause1_Base.from_pointee",
    ["arc_swap.ArcSwapAny"]),
  ("arc_swap.ArcSwapAnyOptionArcSTClause0_Clause0_ProtectedClause0_Clause0_Clause0_BaseClause0_Clause1_Base.empty",
    ["arc_swap.ArcSwapAny"]),
  ("alloc.sync.Arc.Insts.Arc_swapRef_cntRefCnt.from_ptr", []),
  ("alloc.sync.Arc.Insts.Arc_swapRef_cntRefCnt.as_ptr", []),
  ("alloc.sync.Arc.Insts.Arc_swapRef_cntRefCnt.into_ptr", []),
  ("core.option.Option.Insts.Arc_swapRef_cntRefCnt.from_ptr", []),
  ("core.option.Option.Insts.Arc_swapRef_cntRefCnt.as_ptr", []),
  ("core.option.Option.Insts.Arc_swapRef_cntRefCnt.into_ptr", []),
  ("arc_swap.strategy.hybrid.HybridProtection.Insts.CoreBorrowBorrow.borrow",
    ["arc_swap.strategy.hybrid.HybridProtection"]),
  ("arc_swap.strategy.hybrid.HybridProtection.Insts.Arc_swapStrategySealedProtected.into_inner",
    ["arc_swap.strategy.hybrid.HybridProtection"]),
  ("arc_swap.strategy.hybrid.HybridProtection.Insts.Arc_swapStrategySealedProtected.from_inner",
    ["arc_swap.strategy.hybrid.HybridProtection"]),
  ("arc_swap.strategy.hybrid.DefaultConfig.Insts.Arc_swapStrategyHybridConfig.USE_FAST", []),
  ("arc_swap.strategy.hybrid.HybridStrategy.Insts.CoreDefaultDefault.default",
    ["arc_swap.strategy.hybrid.HybridStrategy"]),
  ("arc_swap.strategy.hybrid.HybridStrategy.Insts.Arc_swapStrategySealedInnerStrategyTHybridProtectionClause0_Base.wait_for_readers",
    ["arc_swap.strategy.hybrid.HybridStrategy",
     "core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("arc_swap.strategy.hybrid.HybridStrategy.Insts.Arc_swapStrategySealedInnerStrategyTHybridProtectionClause0_Base.load",
    ["arc_swap.strategy.hybrid.HybridProtection",
     "arc_swap.strategy.hybrid.HybridStrategy",
     "core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"]),
  ("arc_swap.strategy.hybrid.HybridStrategy.Insts.Arc_swapStrategySealedCaSTHybridProtectionClause0_BaseClause0_Base.compare_and_swap",
    ["arc_swap.strategy.hybrid.HybridProtection",
     "arc_swap.strategy.hybrid.HybridStrategy",
     "core.sync.atomic.Atomic",
     "core.sync.atomic.private.Align8"])
]

run_cmd do
  let env ← getEnv
  let listed := boundaryModels.map (·.1.toName)
  if listed.isEmpty then
    throwError "boundaryModels lists nothing"
  let bad := listed.filterMap (check env)
  let edges := boundaryModels.filterMap fun (n, deps) => checkEdges env listed n.toName deps
  unless bad.isEmpty && edges.isEmpty do
    throwError m!"boundaryModels is out of step with the library:\n{"\n".intercalate (bad ++ edges)}"

end Aeneas.Std.BoundaryManifest
