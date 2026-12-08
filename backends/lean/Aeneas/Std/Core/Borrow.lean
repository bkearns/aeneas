/- `core::borrow::Borrow`: a value seen as another type, as `HashMap` lookups use it. -/
module
public import Aeneas.Std.Core.Core
public section

namespace Aeneas.Std

open Result

@[rust_trait "core::borrow::Borrow"]
structure core.borrow.Borrow (Self : Type _) (Borrowed : Type _) where
  borrow : Self → Result Borrowed

/-- Every type borrows as itself. -/
@[expose, rust_fun "core::borrow::{core::borrow::Borrow<@T, @T>}::borrow" -canFail]
def core.borrow.Borrow.Blanket.borrow {T : Type _} (x : T) : T := x

/-- Trait instance -/
@[expose, reducible, rust_trait_impl "core::borrow::Borrow<@T, @T>"]
def core.borrow.Borrow.Blanket (T : Type _) : core.borrow.Borrow T T := {
  borrow x := ok (core.borrow.Borrow.Blanket.borrow x)
}

end Aeneas.Std
