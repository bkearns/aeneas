//! A type with a hand-written `Ser` (what a derive generates), and code that does not touch the
//! traits. The traits and every declaration that names them are holes; the rest is extracted as
//! usual and the file elaborates. Before, the `mutual` block of structures was rejected and each
//! later mention of `Ser` or `Sink` was an unknown identifier.

use dep::{Ser, Sink};

pub struct Point {
    pub x: u32,
    pub y: u32,
}

impl Ser for Point {
    fn ser<S: Sink>(&self, sink: S) -> Result<S::Ok, S::Error> {
        sink.field(&self.x)
    }
}

pub fn write<S: Sink>(p: &Point, sink: S) -> Result<S::Ok, S::Error> {
    p.ser(sink)
}

pub fn sum(p: &Point) -> u32 {
    p.x.wrapping_add(p.y)
}
