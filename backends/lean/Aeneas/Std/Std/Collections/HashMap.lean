/- `std::collections::HashMap`: the map a `HashMap` stands for.

A `HashMap<K, V, S>` is modelled by its entries, a list with at most one entry per key.
The hasher `S` decides where Rust stores an entry, never which entries the map holds,
so the model does not carry it: `S` is a phantom parameter, and the allocator is erased
as it is for `Vec`.

Two choices of the model, both on paths a caller cannot observe:

- A lookup compares the query with every key, in order, and takes the first match. Rust
  compares only the keys whose hash matches, in an unspecified order. The two agree
  whenever `Eq` is an equivalence that does not panic, which `HashMap` already requires.
- A new key goes at the end of the list. Iteration order is what that choice would
  expose, and no iteration method is modelled: Rust's order depends on the hasher's
  random keys, so a model of it must be opaque.
-/
module
public import Aeneas.Std.Core.Borrow
public import Aeneas.Std.Core.Cmp
public import Aeneas.Std.Core.Core
public import Aeneas.Std.Slice
public section

namespace Aeneas.Std

open Result

@[rust_type "std::hash::random::RandomState"]
structure std.hash.random.RandomState where
  k0 : U64
  k1 : U64

/-- Cloning a `RandomState` copies its keys, so the clone hashes as the original does. -/
@[expose, rust_fun "std::hash::random::{core::clone::Clone<std::hash::random::RandomState>}::clone"
    -canFail]
def std.hash.random.RandomState.clone (s : std.hash.random.RandomState) :
    std.hash.random.RandomState := s

/-- Trait instance -/
@[expose, reducible, rust_trait_impl "core::clone::Clone<std::hash::random::RandomState>"]
def core.clone.CloneRandomState : core.clone.Clone std.hash.random.RandomState := {
  clone s := ok (std.hash.random.RandomState.clone s)
}

@[rust_type "std::collections::hash::map::HashMap" (keepParams := [true, true, true, false])]
structure std.collections.hash.map.HashMap (K V S : Type) where
  entries : Slice (K × V)

namespace std.collections.hash.map.HashMap

/-- The position of the first entry whose key, borrowed as a `Q`, equals `q`. -/
def find {K V Q : Type} (borrowInst : core.borrow.Borrow K Q) (eqInst : core.cmp.Eq Q)
    (entries : List (K × V)) (q : Q) : Result (Option Nat) := do
  let hits ← entries.mapM fun (k, _) => do
    let b ← borrowInst.borrow k
    eqInst.partialEqInst.eq q b
  ok (hits.findIdx? id)

end std.collections.hash.map.HashMap

@[expose, rust_fun
  "std::collections::hash::map::{std::collections::hash::map::HashMap<@K, @V, std::hash::random::RandomState, alloc::alloc::Global>}::new"
  -canFail]
def std.collections.hash.map.HashMapKVRandomStateGlobal.new (K V : Type) :
    std.collections.hash.map.HashMap K V std.hash.random.RandomState :=
  { entries := Slice.new (K × V) }

@[expose, rust_fun
  "std::collections::hash::map::{std::collections::hash::map::HashMap<@K, @V, @S, @A>}::len"
  -canFail (keepParams := [true, true, true, false])]
def std.collections.hash.map.HashMap.len {K V S : Type}
    (m : std.collections.hash.map.HashMap K V S) : Usize :=
  m.entries.len

@[expose, rust_fun
  "std::collections::hash::map::{std::collections::hash::map::HashMap<@K, @V, @S, @A>}::is_empty"
  -canFail (keepParams := [true, true, true, false])]
def std.collections.hash.map.HashMap.is_empty {K V S : Type}
    (m : std.collections.hash.map.HashMap K V S) : Bool :=
  m.entries.val.isEmpty

@[expose, rust_fun
  "std::collections::hash::map::{std::collections::hash::map::HashMap<@K, @V, @S, @A>}::get"
  (keepParams := [true, true, true, false, true, false])
  (keepTraitClauses := [false, false, false, true, false, true])]
def std.collections.hash.map.HashMap.get {K V S Q : Type}
    (borrowInst : core.borrow.Borrow K Q) (eqInst : core.cmp.Eq Q)
    (m : std.collections.hash.map.HashMap K V S) (q : Q) : Result (Option V) := do
  match ← std.collections.hash.map.HashMap.find borrowInst eqInst m.entries.val q with
  | none => ok none
  | some i => ok (m.entries.val[i]?.map Prod.snd)

@[expose, rust_fun
  "std::collections::hash::map::{std::collections::hash::map::HashMap<@K, @V, @S, @A>}::contains_key"
  (keepParams := [true, true, true, false, true, false])
  (keepTraitClauses := [false, false, false, true, false, true])]
def std.collections.hash.map.HashMap.contains_key {K V S Q : Type}
    (borrowInst : core.borrow.Borrow K Q) (eqInst : core.cmp.Eq Q)
    (m : std.collections.hash.map.HashMap K V S) (q : Q) : Result Bool := do
  let i ← std.collections.hash.map.HashMap.find borrowInst eqInst m.entries.val q
  ok i.isSome

/-- `insert` on a present key keeps the stored key and replaces its value, as Rust does. -/
@[expose, rust_fun
  "std::collections::hash::map::{std::collections::hash::map::HashMap<@K, @V, @S, @A>}::insert"
  (keepParams := [true, true, true, false, false])
  (keepTraitClauses := [true, false, false])]
def std.collections.hash.map.HashMap.insert {K V S : Type} (eqInst : core.cmp.Eq K)
    (m : std.collections.hash.map.HashMap K V S) (k : K) (v : V) :
    Result (Option V × std.collections.hash.map.HashMap K V S) := do
  let l := m.entries.val
  match ← std.collections.hash.map.HashMap.find (core.borrow.Borrow.Blanket K) eqInst l k with
  | some i =>
    let old := l[i]?.map Prod.snd
    let l' := l.modify i fun (stored, _) => (stored, v)
    ok (old, { entries := .from l' (by simp only [l', List.length_modify]; exact m.entries.property) })
  | none =>
    if h : l.length + 1 ≤ Usize.max then
      ok (none, { entries := .from (l ++ [(k, v)]) (by simp; omega) })
    else
      fail .maximumSizeExceeded

@[expose, rust_fun
  "std::collections::hash::map::{std::collections::hash::map::HashMap<@K, @V, @S, @A>}::remove"
  (keepParams := [true, true, true, false, true, false])
  (keepTraitClauses := [false, false, false, true, false, true])]
def std.collections.hash.map.HashMap.remove {K V S Q : Type}
    (borrowInst : core.borrow.Borrow K Q) (eqInst : core.cmp.Eq Q)
    (m : std.collections.hash.map.HashMap K V S) (q : Q) :
    Result (Option V × std.collections.hash.map.HashMap K V S) := do
  match ← std.collections.hash.map.HashMap.find borrowInst eqInst m.entries.val q with
  | none => ok (none, m)
  | some i =>
    have h : (m.entries.val.eraseIdx i).length ≤ Usize.max :=
      Nat.le_trans (List.length_eraseIdx_le _ _) m.entries.property
    ok (m.entries.val[i]?.map Prod.snd, { entries := .from (m.entries.val.eraseIdx i) h })

/-- Cloning copies every entry; the clone shares nothing with the original. -/
@[expose, rust_fun
  "std::collections::hash::map::{core::clone::Clone<std::collections::hash::map::HashMap<@K, @V, @S, @A>>}::clone"
  (keepParams := [true, true, true, false])
  (keepTraitClauses := [true, true, false, false])]
def std.collections.hash.map.HashMap.clone {K V S : Type}
    (cloneK : core.clone.Clone K) (cloneV : core.clone.Clone V)
    (m : std.collections.hash.map.HashMap K V S) :
    Result (std.collections.hash.map.HashMap K V S) := do
  let entries ← Slice.clone (fun (k, v) => do ok (← cloneK.clone k, ← cloneV.clone v)) m.entries
  ok { entries }

/-- Trait instance -/
@[expose, reducible, rust_trait_impl
  "core::clone::Clone<std::collections::hash::map::HashMap<@K, @V, @S, @A>>"
  (keepParams := [true, true, true, false])
  (keepTraitClauses := [true, true, false, false])]
def core.clone.CloneHashMap {K V S : Type}
    (cloneK : core.clone.Clone K) (cloneV : core.clone.Clone V) :
    core.clone.Clone (std.collections.hash.map.HashMap K V S) := {
  clone := std.collections.hash.map.HashMap.clone cloneK cloneV
}

/-! What a caller's proof needs: a new map is empty, and `remove` takes out the entry
`get` would have returned. -/

theorem std.collections.hash.map.HashMap.new_entries (K V : Type) :
    (std.collections.hash.map.HashMapKVRandomStateGlobal.new K V).entries.val = [] :=
  Slice.new_val (K × V)

theorem std.collections.hash.map.HashMap.remove_get {K V S Q : Type}
    (borrowInst : core.borrow.Borrow K Q) (eqInst : core.cmp.Eq Q)
    (m : std.collections.hash.map.HashMap K V S) (q : Q) (o : Option V)
    (m' : std.collections.hash.map.HashMap K V S)
    (h : std.collections.hash.map.HashMap.remove borrowInst eqInst m q = ok (o, m')) :
    std.collections.hash.map.HashMap.get borrowInst eqInst m q = ok o := by
  simp only [std.collections.hash.map.HashMap.remove, std.collections.hash.map.HashMap.get]
    at h ⊢
  cases hf : std.collections.hash.map.HashMap.find borrowInst eqInst m.entries.val q with
  | ret i => cases i <;> simp_all
  | vis e k => simp_all
  | div => simp_all

end Aeneas.Std
