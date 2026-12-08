//@ [!lean] skip

//! Regression test for the `std::fs` and `std::path` boundary models.
//!
//! The file system is state outside the program: whether a read succeeds and what it returns
//! depend on what other processes did. So `std::fs` is opaque, every operation an uninterpreted
//! function returning a `Result` that may be either outcome. `Path` and `PathBuf` are opaque
//! too: joining and taking a parent follow platform rules (an absolute component replaces the
//! base), which a value model would have to restate. The shapes are the ones ferrosa's storage
//! code uses: files named under a data directory, whole-file reads and writes, and renames.

use std::ffi::OsStr;
use std::fs::{self, File, OpenOptions};
use std::io;
use std::path::{Path, PathBuf};

pub fn data_file(dir: &Path, name: &str) -> PathBuf {
    dir.join(name)
}

pub fn owned(dir: String) -> PathBuf {
    PathBuf::from(dir)
}

pub fn under(dir: &str) -> PathBuf {
    Path::new(dir).to_path_buf()
}

pub fn load(path: &Path) -> io::Result<Vec<u8>> {
    fs::read(path)
}

pub fn store(path: &Path, bytes: &[u8]) -> io::Result<()> {
    fs::write(path, bytes)
}

pub fn publish(tmp: &Path, dest: &Path) -> io::Result<()> {
    fs::rename(tmp, dest)
}

pub fn ensure_dir(dir: &Path) -> io::Result<()> {
    fs::create_dir_all(dir)
}

pub fn discard(path: &Path) -> io::Result<()> {
    fs::remove_file(path)
}

pub fn size(path: &Path) -> io::Result<u64> {
    Ok(fs::metadata(path)?.len())
}

pub fn present(path: &Path) -> bool {
    path.exists()
}

pub fn open_existing(path: &Path) -> io::Result<File> {
    File::open(path)
}

pub fn create(path: &Path) -> io::Result<File> {
    File::create(path)
}

pub fn open_rw(path: &Path) -> io::Result<File> {
    OpenOptions::new()
        .read(true)
        .write(true)
        .create(true)
        .open(path)
}

pub fn truncate(file: &File, len: u64) -> io::Result<()> {
    file.set_len(len)
}

pub fn parent_of(path: &Path) -> Option<PathBuf> {
    path.parent().map(|p| p.to_path_buf())
}

pub fn sibling(dir: &PathBuf, name: &str) -> PathBuf {
    dir.join(name)
}

pub fn name_of(path: &Path) -> Option<&OsStr> {
    path.file_name()
}
