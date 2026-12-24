// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Algorithms open source project
//
// Copyright (c) 2020-2021 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

public import Cardinal
public import Sequence

public struct CycledTimesCollection<Base: Swift::Collection> {
    @usableFromInline
    internal let inner: Sequence.Repetition<Base>

    @inlinable
    internal init(base: Base, times: Int) {
        precondition(times >= 0, "Can't cycle a negative number of times")
        self.inner = Sequence.Repetition(base: base, count: Cardinal(UInt(times)))
    }
}

extension CycledTimesCollection: Swift::Collection {
    public typealias Element = Base.Element

    @inlinable
    public var startIndex: Index { Index(inner.startIndex) }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex) }

    @inlinable
    public func index(after i: Index) -> Index {
        Index(inner.index(after: i.inner))
    }

    @inlinable
    public subscript(_ index: Index) -> Element { inner[index.inner] }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int) -> Index {
        Index(inner.index(i.inner, offsetBy: distance))
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int, limitedBy limit: Index) -> Index? {
        inner.index(i.inner, offsetBy: distance, limitedBy: limit.inner).map(Index.init)
    }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        inner.distance(from: start.inner, to: end.inner)
    }

    @inlinable
    public var count: Int { inner.count }
}

extension CycledTimesCollection: Swift::BidirectionalCollection
where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        Index(inner.index(before: i.inner))
    }
}

extension CycledTimesCollection: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension CycledTimesCollection: Swift::LazySequenceProtocol, Swift::LazyCollectionProtocol
where Base: Swift::LazySequenceProtocol {}
