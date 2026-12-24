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

public struct CompactedCollection<Base: Swift::Collection, Element>: Swift::Collection
where Base.Element == Element? {

    @usableFromInline
    internal let inner: Inner

    @inlinable
    internal init(base: Base) {
        self.inner = base.lazy.compactMap { $0 }
        self.startIndex = Index(base: inner.startIndex)
    }

    public var startIndex: Index
}

extension CompactedCollection {
    @inlinable
    public var endIndex: Index { Index(base: inner.endIndex) }

    @inlinable
    public subscript(position: Index) -> Element { inner[position.base] }

    @inlinable
    public func index(after i: Index) -> Index {
        precondition(i != endIndex, "Index out of bounds")
        return Index(base: inner.index(after: i.base))
    }
}

extension CompactedCollection: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        precondition(i != startIndex, "Index out of bounds")
        return Index(base: inner.index(before: i.base))
    }
}

extension CompactedCollection: Swift::LazySequenceProtocol, Swift::LazyCollectionProtocol
where Base: Swift::LazySequenceProtocol {}

extension CompactedCollection {
    @usableFromInline
    internal typealias Inner = LazyMapSequence<LazyFilterSequence<LazyMapSequence<Base, Element?>>, Element>
}
