/- `std::fs`, `std::path`, `std::ffi::OsStr` and `std::io::Error`: a modelling boundary, not a
specification.

The file system is state outside the program. Whether `fs::read` succeeds, and what it returns,
depends on what this and other processes did before, so a value model would be unsound. Every
operation here is uninterpreted, and every result is a `core.result.Result` that may be either
outcome. `Path`, `PathBuf` and `OsStr` are opaque too: `join` and `parent` follow platform rules
(an absolute component replaces the base, `..` is not resolved), and restating them would be a
specification this model does not attempt. `io::Error` is opaque: nothing is said about which
error a failure carries.

What the model does not capture, and what a proof must therefore not use:

* **Anything about the file system.** Not that a `write` followed by a `read` returns the bytes
  written, not that `create_dir_all` makes `exists` true, not that `rename` moves anything.
* **Anything about paths.** Not that `join` then `parent` gives the base back, nor that
  `file_name` of `join dir n` is `n`.
* **Calls are functions of their arguments.** Two `fs::read`s of one path are equal in the model,
  and in Rust they can differ. A proof must not relate two calls on the same arguments.
* **No `sorryAx` marks such a proof.** The `sorry` stubs these replace showed it under
  `#print axioms`; an `opaque` adds no axiom. This is why these are counted as boundary models
  (`BoundaryManifest.lean`), never as closed.

Three conversions are value models, because they are exact: `Path: AsRef<Path>` and
`[T]: AsRef<[T]>` are the identity, and `&T: AsRef<U>` delegates to `T: AsRef<U>`, as in Rust.
They sit here because `fs` takes its arguments through `AsRef`.

The declarations were produced by aeneas from `tests/src/fs_boundary.rs` and then made opaque, so
their names and trait-clause shapes are the ones extraction expects.
-/
module
public import Aeneas.Std.Core.Convert
public import Aeneas.Std.Core.CoreResult
public import Aeneas.Std.Alloc
public import Aeneas.Std.Slice
public import Aeneas.Std.String
public section

namespace Aeneas.Std

open Result

/-! ## Conversions `fs` takes its arguments through -/

/-- `&T: AsRef<U>` delegates to `T: AsRef<U>`, as in Rust. -/
@[expose, rust_fun "core::convert::{core::convert::AsRef<&'0 @T, @U>}::as_ref"]
def Shared0T.Insts.CoreConvertAsRef.as_ref {T : Type _} {U : Type _}
    (AsRefInst : core.convert.AsRef T U) : T → Result U :=
  AsRefInst.as_ref

/-- Trait instance -/
@[expose, reducible, rust_trait_impl "core::convert::AsRef<&'0 @T, @U>"]
def Shared0T.Insts.CoreConvertAsRef {T : Type _} {U : Type _}
    (AsRefInst : core.convert.AsRef T U) : core.convert.AsRef T U := {
  as_ref := Shared0T.Insts.CoreConvertAsRef.as_ref AsRefInst
}

/-- `[T]: AsRef<[T]>` is the identity. -/
@[expose, rust_fun "core::convert::{core::convert::AsRef<[@T], [@T]>}::as_ref"]
def Slice.Insts.CoreConvertAsRefSlice.as_ref {T : Type _} : Slice T → Result (Slice T) :=
  fun x => ok x

/-- Trait instance -/
@[expose, reducible, rust_trait_impl "core::convert::AsRef<[@T], [@T]>"]
def Slice.Insts.CoreConvertAsRefSlice (T : Type _) : core.convert.AsRef (Slice T) (Slice T) := {
  as_ref := Slice.Insts.CoreConvertAsRefSlice.as_ref
}

/-! ## The boundary -/

/-- [core::io::error::Error]
    Name pattern: [core::io::error::Error] -/
opaque core.io.error.ErrorState : Type

@[expose, rust_type "core::io::error::Error" (body := .opaque)]
def core.io.error.Error : Type := core.io.error.ErrorState

/-- [std::ffi::os_str::OsStr]
    Name pattern: [std::ffi::os_str::OsStr] -/
opaque std.ffi.os_str.OsStrState : Type

@[expose, rust_type "std::ffi::os_str::OsStr" (body := .opaque)]
def std.ffi.os_str.OsStr : Type := std.ffi.os_str.OsStrState

/-- [std::ffi::os_str::{impl core::convert::AsRef<std::ffi::os_str::OsStr> for str}::as_ref]:
    Name pattern: [std::ffi::os_str::{core::convert::AsRef<str, std::ffi::os_str::OsStr>}::as_ref] -/
@[rust_fun
  "std::ffi::os_str::{core::convert::AsRef<str, std::ffi::os_str::OsStr>}::as_ref"]
opaque Str.Insts.CoreConvertAsRefOsStr.as_ref
  : Str → Result std.ffi.os_str.OsStr

/-- Trait implementation: [std::ffi::os_str::{impl core::convert::AsRef<std::ffi::os_str::OsStr> for str}]
    Name pattern: [core::convert::AsRef<str, std::ffi::os_str::OsStr>] -/
@[expose, reducible, rust_trait_impl
  "core::convert::AsRef<str, std::ffi::os_str::OsStr>"]
def Str.Insts.CoreConvertAsRefOsStr : core.convert.AsRef Str
  std.ffi.os_str.OsStr := {
  as_ref := Str.Insts.CoreConvertAsRefOsStr.as_ref
}

/-- [std::fs::File]
    Name pattern: [std::fs::File] -/
opaque std.fs.FileState : Type

@[expose, rust_type "std::fs::File" (body := .opaque)]
def std.fs.File : Type := std.fs.FileState

/-- [std::fs::Metadata]
    Name pattern: [std::fs::Metadata] -/
opaque std.fs.MetadataState : Type

@[expose, rust_type "std::fs::Metadata" (body := .opaque)]
def std.fs.Metadata : Type := std.fs.MetadataState

/-- [std::fs::OpenOptions]
    Name pattern: [std::fs::OpenOptions] -/
opaque std.fs.OpenOptionsState : Type

@[expose, rust_type "std::fs::OpenOptions" (body := .opaque)]
def std.fs.OpenOptions : Type := std.fs.OpenOptionsState

/-- [std::path::Path]
    Name pattern: [std::path::Path] -/
opaque std.path.PathState : Type

@[expose, rust_type "std::path::Path" (body := .opaque)]
def std.path.Path : Type := std.path.PathState

/-- [std::fs::read]:
    Name pattern: [std::fs::read] -/
@[rust_fun "std::fs::read"]
opaque std.fs.read
  {P : Type _} (coreconvertAsRefPPathInst : core.convert.AsRef P std.path.Path)
  :
  P → Result (core.result.Result (alloc.vec.Vec Std.U8) core.io.error.Error)

/-- [std::fs::write]:
    Name pattern: [std::fs::write] -/
@[rust_fun "std::fs::write"]
opaque std.fs.write
  {P : Type _} {C : Type _} (coreconvertAsRefPPathInst : core.convert.AsRef P
  std.path.Path) (coreconvertAsRefCSliceU8Inst : core.convert.AsRef C (Slice
  Std.U8)) :
  P → C → Result (core.result.Result Unit core.io.error.Error)

/-- [std::fs::{std::fs::File}::open]:
    Name pattern: [std::fs::{std::fs::File}::open] -/
@[rust_fun "std::fs::{std::fs::File}::open"]
opaque std.fs.File.open
  {P : Type _} (coreconvertAsRefPPathInst : core.convert.AsRef P std.path.Path)
  :
  P → Result (core.result.Result std.fs.File core.io.error.Error)

/-- [std::fs::{std::fs::File}::create]:
    Name pattern: [std::fs::{std::fs::File}::create] -/
@[rust_fun "std::fs::{std::fs::File}::create"]
opaque std.fs.File.create
  {P : Type _} (coreconvertAsRefPPathInst : core.convert.AsRef P std.path.Path)
  :
  P → Result (core.result.Result std.fs.File core.io.error.Error)

/-- [std::fs::{std::fs::File}::set_len]:
    Name pattern: [std::fs::{std::fs::File}::set_len] -/
@[rust_fun "std::fs::{std::fs::File}::set_len"]
opaque std.fs.File.set_len
  :
  std.fs.File → Std.U64 → Result (core.result.Result Unit
    core.io.error.Error)

/-- [std::fs::{std::fs::OpenOptions}::new]:
    Name pattern: [std::fs::{std::fs::OpenOptions}::new] -/
@[rust_fun "std::fs::{std::fs::OpenOptions}::new"]
opaque std.fs.OpenOptions.new : Result std.fs.OpenOptions

/-- [std::fs::{std::fs::OpenOptions}::read]:
    Name pattern: [std::fs::{std::fs::OpenOptions}::read] -/
@[rust_fun "std::fs::{std::fs::OpenOptions}::read"]
opaque std.fs.OpenOptions.read
  :
  std.fs.OpenOptions → Bool → Result (std.fs.OpenOptions ×
    (std.fs.OpenOptions → std.fs.OpenOptions))

/-- [std::fs::{std::fs::OpenOptions}::write]:
    Name pattern: [std::fs::{std::fs::OpenOptions}::write] -/
@[rust_fun "std::fs::{std::fs::OpenOptions}::write"]
opaque std.fs.OpenOptions.write
  :
  std.fs.OpenOptions → Bool → Result (std.fs.OpenOptions ×
    (std.fs.OpenOptions → std.fs.OpenOptions))

/-- [std::fs::{std::fs::OpenOptions}::create]:
    Name pattern: [std::fs::{std::fs::OpenOptions}::create] -/
@[rust_fun "std::fs::{std::fs::OpenOptions}::create"]
opaque std.fs.OpenOptions.create
  :
  std.fs.OpenOptions → Bool → Result (std.fs.OpenOptions ×
    (std.fs.OpenOptions → std.fs.OpenOptions))

/-- [std::fs::{std::fs::OpenOptions}::open]:
    Name pattern: [std::fs::{std::fs::OpenOptions}::open] -/
@[rust_fun "std::fs::{std::fs::OpenOptions}::open"]
opaque std.fs.OpenOptions.open
  {P : Type _} (coreconvertAsRefPPathInst : core.convert.AsRef P std.path.Path)
  :
  std.fs.OpenOptions → P → Result (core.result.Result std.fs.File
    core.io.error.Error)

/-- [std::fs::{std::fs::Metadata}::len]:
    Name pattern: [std::fs::{std::fs::Metadata}::len] -/
@[rust_fun "std::fs::{std::fs::Metadata}::len"]
opaque std.fs.Metadata.len : std.fs.Metadata → Result Std.U64

/-- [std::fs::remove_file]:
    Name pattern: [std::fs::remove_file] -/
@[rust_fun "std::fs::remove_file"]
opaque std.fs.remove_file
  {P : Type _} (coreconvertAsRefPPathInst : core.convert.AsRef P std.path.Path)
  :
  P → Result (core.result.Result Unit core.io.error.Error)

/-- [std::fs::metadata]:
    Name pattern: [std::fs::metadata] -/
@[rust_fun "std::fs::metadata"]
opaque std.fs.metadata
  {P : Type _} (coreconvertAsRefPPathInst : core.convert.AsRef P std.path.Path)
  :
  P → Result (core.result.Result std.fs.Metadata core.io.error.Error)

/-- [std::fs::rename]:
    Name pattern: [std::fs::rename] -/
@[rust_fun "std::fs::rename"]
opaque std.fs.rename
  {P : Type _} {Q : Type _} (coreconvertAsRefPPathInst : core.convert.AsRef P
  std.path.Path) (coreconvertAsRefQPathInst : core.convert.AsRef Q
  std.path.Path) :
  P → Q → Result (core.result.Result Unit core.io.error.Error)

/-- [std::fs::create_dir_all]:
    Name pattern: [std::fs::create_dir_all] -/
@[rust_fun "std::fs::create_dir_all"]
opaque std.fs.create_dir_all
  {P : Type _} (coreconvertAsRefPPathInst : core.convert.AsRef P std.path.Path)
  :
  P → Result (core.result.Result Unit core.io.error.Error)

/-- [std::path::PathBuf]
    Name pattern: [std::path::PathBuf] -/
opaque std.path.PathBufState : Type

@[expose, rust_type "std::path::PathBuf" (body := .opaque)]
def std.path.PathBuf : Type := std.path.PathBufState

/-- [std::path::{impl core::convert::From<alloc::string::String> for std::path::PathBuf}::from]:
    Name pattern: [std::path::{core::convert::From<std::path::PathBuf, alloc::string::String>}::from] -/
@[rust_fun
  "std::path::{core::convert::From<std::path::PathBuf, alloc::string::String>}::from"]
opaque std.path.PathBuf.Insts.CoreConvertFromString.from
  : String → Result std.path.PathBuf

/-- [std::path::{impl core::ops::deref::Deref<std::path::Path> for std::path::PathBuf}::deref]:
    Name pattern: [std::path::{core::ops::deref::Deref<std::path::PathBuf, std::path::Path>}::deref] -/
@[rust_fun
  "std::path::{core::ops::deref::Deref<std::path::PathBuf, std::path::Path>}::deref"]
opaque std.path.PathBuf.Insts.CoreOpsDerefDerefPath.deref
  : std.path.PathBuf → Result std.path.Path

/-- [std::path::{std::path::Path}::new]:
    Name pattern: [std::path::{std::path::Path}::new] -/
@[rust_fun "std::path::{std::path::Path}::new"]
opaque std.path.Path.new
  {S : Type _} (coreconvertAsRefSOsStrInst : core.convert.AsRef S
  std.ffi.os_str.OsStr) :
  S → Result std.path.Path

/-- [std::path::{std::path::Path}::to_path_buf]:
    Name pattern: [std::path::{std::path::Path}::to_path_buf] -/
@[rust_fun "std::path::{std::path::Path}::to_path_buf"]
opaque std.path.Path.to_path_buf
  : std.path.Path → Result std.path.PathBuf

/-- [std::path::{std::path::Path}::parent]:
    Name pattern: [std::path::{std::path::Path}::parent] -/
@[rust_fun "std::path::{std::path::Path}::parent"]
opaque std.path.Path.parent
  : std.path.Path → Result (Option std.path.Path)

/-- [std::path::{std::path::Path}::file_name]:
    Name pattern: [std::path::{std::path::Path}::file_name] -/
@[rust_fun "std::path::{std::path::Path}::file_name"]
opaque std.path.Path.file_name
  : std.path.Path → Result (Option std.ffi.os_str.OsStr)

/-- [std::path::{std::path::Path}::join]:
    Name pattern: [std::path::{std::path::Path}::join] -/
@[rust_fun "std::path::{std::path::Path}::join"]
opaque std.path.Path.join
  {P : Type _} (coreconvertAsRefPPathInst : core.convert.AsRef P std.path.Path)
  :
  std.path.Path → P → Result std.path.PathBuf

/-- [std::path::{std::path::Path}::exists]:
    Name pattern: [std::path::{std::path::Path}::exists] -/
@[rust_fun "std::path::{std::path::Path}::exists"]
opaque std.path.Path.exists : std.path.Path → Result Bool

/-- [std::path::{impl core::convert::AsRef<std::path::Path> for std::path::Path}::as_ref]:
    Name pattern: [std::path::{core::convert::AsRef<std::path::Path, std::path::Path>}::as_ref] -/
@[expose, rust_fun
  "std::path::{core::convert::AsRef<std::path::Path, std::path::Path>}::as_ref"]
def std.path.Path.Insts.CoreConvertAsRefPath.as_ref
  : std.path.Path → Result std.path.Path
  := fun p => ok p

/-- Trait implementation: [std::path::{impl core::convert::AsRef<std::path::Path> for std::path::Path}]
    Name pattern: [core::convert::AsRef<std::path::Path, std::path::Path>] -/
@[expose, reducible, rust_trait_impl
  "core::convert::AsRef<std::path::Path, std::path::Path>"]
def std.path.Path.Insts.CoreConvertAsRefPath : core.convert.AsRef std.path.Path
  std.path.Path := {
  as_ref := std.path.Path.Insts.CoreConvertAsRefPath.as_ref
}

/-- [std::path::{impl core::convert::AsRef<std::path::Path> for str}::as_ref]:
    Name pattern: [std::path::{core::convert::AsRef<str, std::path::Path>}::as_ref] -/
@[rust_fun "std::path::{core::convert::AsRef<str, std::path::Path>}::as_ref"]
opaque Str.Insts.CoreConvertAsRefPath.as_ref
  : Str → Result std.path.Path

/-- Trait implementation: [std::path::{impl core::convert::AsRef<std::path::Path> for str}]
    Name pattern: [core::convert::AsRef<str, std::path::Path>] -/
@[expose, reducible, rust_trait_impl "core::convert::AsRef<str, std::path::Path>"]
def Str.Insts.CoreConvertAsRefPath : core.convert.AsRef Str std.path.Path := {
  as_ref := Str.Insts.CoreConvertAsRefPath.as_ref
}

end Aeneas.Std
