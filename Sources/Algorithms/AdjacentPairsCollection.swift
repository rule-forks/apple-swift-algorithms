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

public struct AdjacentPairsCollection<Base: Swift::Collection> {
    @usableFromInline
    internal let inner: WindowsOfCountCollection<Base>

    @inlinable
    internal init(base: Base) {
        self.inner = WindowsOfCountCollection(base: base, windowSize: 2)
    }
}

extension AdjacentPairsCollection: Swift::Collection {
    @inlinable
    public var startIndex: Index { Index(inner.startIndex) }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex) }

    @inlinable
    public func index(after i: Index) -> Index {
        Index(inner.index(after: i.inner))
    }

    @inlinable
    public subscript(position: Index) -> (Base.Element, Base.Element) {
        let pair = inner[position.inner]
        return (pair[pair.startIndex], pair[pair.index(after: pair.startIndex)])
    }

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

extension AdjacentPairsCollection: Swift::BidirectionalCollection
where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        Index(inner.index(before: i.inner))
    }
}

extension AdjacentPairsCollection: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension AdjacentPairsCollection: Swift::LazySequenceProtocol, Swift::LazyCollectionProtocol
where Base: Swift::LazySequenceProtocol {}
