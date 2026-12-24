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

public import Collection

public struct ChunksOfCountCollection<Base: Swift::Collection> {
    @usableFromInline
    internal let inner: Collection.Pieces<Base>

    @inlinable
    internal init(inner: Collection.Pieces<Base>) {
        self.inner = inner
    }
}

extension ChunksOfCountCollection {
    public typealias Element = Base.SubSequence
}

extension ChunksOfCountCollection: Swift::Collection {
    @inlinable
    public var startIndex: Index { Index(inner.startIndex) }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex) }

    @inlinable
    public func index(after i: Index) -> Index {
        Index(inner.index(after: i.inner))
    }

    @inlinable
    public subscript(i: Index) -> Element { inner[i.inner] }
}

extension ChunksOfCountCollection: Swift::BidirectionalCollection, Swift::RandomAccessCollection
where Base: Swift::RandomAccessCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        Index(inner.index(before: i.inner))
    }
}

extension ChunksOfCountCollection {
    @inlinable
    public var count: Int { inner.count }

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
}

extension ChunksOfCountCollection: Swift::LazySequenceProtocol where Base: Swift::LazySequenceProtocol {}

extension ChunksOfCountCollection: Swift::LazyCollectionProtocol where Base: Swift::LazyCollectionProtocol {}
