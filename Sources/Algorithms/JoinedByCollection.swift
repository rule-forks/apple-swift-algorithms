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

public import Sequence

public struct JoinedByCollection<Base: Swift::Collection, Separator: Swift::Collection>
where Base.Element: Swift::Collection, Base.Element.Element == Separator.Element {
    @usableFromInline
    internal let inner: Sequence.Join<Base, Separator>

    @inlinable
    internal init(base: Base, separator: Separator) {
        self.inner = Sequence.Join(base: base, separator: separator)
    }
}

extension JoinedByCollection: Swift::Collection {
    @inlinable
    public var startIndex: Index { Index(inner.startIndex) }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex) }

    @inlinable
    public func index(after index: Index) -> Index {
        Index(inner.index(after: index.inner))
    }

    @inlinable
    public subscript(position: Index) -> Base.Element.Element { inner[position.inner] }

    @inlinable
    public func index(_ index: Index, offsetBy distance: Int) -> Index {
        Index(inner.index(index.inner, offsetBy: distance))
    }

    @inlinable
    public func index(_ index: Index, offsetBy distance: Int, limitedBy limit: Index) -> Index? {
        inner.index(index.inner, offsetBy: distance, limitedBy: limit.inner).map(Index.init)
    }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        inner.distance(from: start.inner, to: end.inner)
    }
}

extension JoinedByCollection: Swift::BidirectionalCollection
where
    Base: Swift::BidirectionalCollection,
    Base.Element: Swift::BidirectionalCollection,
    Separator: Swift::BidirectionalCollection
{
    @inlinable
    public func index(before index: Index) -> Index {
        Index(inner.index(before: index.inner))
    }
}

extension JoinedByCollection: Swift::LazySequenceProtocol, Swift::LazyCollectionProtocol
where Base: Swift::LazySequenceProtocol {}
