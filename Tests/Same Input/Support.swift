/// Counts the calls of a closure, the elements pulled from a one-pass sequence, and throws where the input says so.
final class Meter {
    var calls = 0
    let failAt: Int
    let written: Bool

    /// A count that is not written is not thrown at either: where the error comes would tell it.
    init(_ failAt: Int = 0, written: Bool = true) {
        self.failAt = written ? failAt : 0
        self.written = written
    }

    var count: String { written ? String(calls) : "-" }

    func call() { calls += 1 }

    func attempt() throws {
        calls += 1
        if calls == failAt { throw Stopped() }
    }
}

struct Stopped: Error {}

/// A collection that only goes forward.
struct Forward<Base: RandomAccessCollection>: Collection {
    struct Index: Comparable, Hashable {
        let offset: Int
        static func < (lhs: Index, rhs: Index) -> Bool { lhs.offset < rhs.offset }
    }

    let base: Base
    var startIndex: Index { Index(offset: 0) }
    var endIndex: Index { Index(offset: base.count) }
    func index(after i: Index) -> Index { Index(offset: i.offset + 1) }
    subscript(i: Index) -> Base.Element { base[base.index(base.startIndex, offsetBy: i.offset)] }
}

/// A sequence that is read once, and tells how much of it was read.
struct OnePass<Element>: Sequence, IteratorProtocol {
    final class Source {
        var rest: [Element]
        var place = 0
        init(_ elements: [Element]) { rest = elements }
    }

    let source: Source
    init(_ elements: [Element]) { source = Source(elements) }
    var pulls: Int { source.place }

    mutating func next() -> Element? {
        guard source.place < source.rest.count else { return nil }
        defer { source.place += 1 }
        return source.rest[source.place]
    }
}

struct Seeded: RandomNumberGenerator {
    var state: UInt64
    var draws = 0

    mutating func next() -> UInt64 {
        draws += 1
        state &+= 0x9E37_79B9_7F4A_7C15
        var word = state
        word = (word ^ (word >> 30)) &* 0xBF58_476D_1CE4_E5B9
        word = (word ^ (word >> 27)) &* 0x94D0_49BB_1331_11EB
        return word ^ (word >> 31)
    }
}

/// How an element is written and what a closure reads of it.
struct Reading<Element> {
    let show: (Element) -> String
    let key: (Element) -> Int

    func list<S: Sequence>(_ sequence: S) -> String where S.Element == Element {
        "[" + sequence.prefix(400).map(show).joined(separator: ",") + "]"
    }

    func lists<S: Sequence>(_ sequence: S) -> String where S.Element: Sequence, S.Element.Element == Element {
        "[" + sequence.prefix(400).map { list($0) }.joined(separator: ";") + "]"
    }
}

/// Reads a lazy result element by element, and notes after each how often the closure ran.
func lazily<S: Sequence>(_ sequence: S, _ meter: Meter, _ show: (S.Element) -> String) -> String {
    var written = "made after \(meter.count); underestimated \(sequence.underestimatedCount);"
    var iterator = sequence.makeIterator()
    var taken = 0
    while taken < 300, let element = iterator.next() {
        written += "\(show(element))@\(meter.count) "
        taken += 1
    }
    if taken < 300 { written += "end \(iterator.next() == nil)@\(meter.count)" }
    return written
}
