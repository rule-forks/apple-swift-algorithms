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

public struct InterspersedSequence<Base: Swift::Sequence> {
    @usableFromInline
    internal let inner: Sequence.Interspersion<Base>

    @inlinable
    internal init(base: Base, separator: Base.Element) {
        self.inner = Sequence.Interspersion(base: base, separator: separator)
    }
}

extension InterspersedSequence: Swift::Sequence {
    @inlinable
    public func makeIterator() -> InterspersedSequence<Base>.Iterator {
        Iterator(inner: inner.makeIterator())
    }
}

extension InterspersedSequence: Swift::Collection where Base: Swift::Collection {
    @inlinable
    public var startIndex: Index { Index(inner.startIndex) }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex) }

    @inlinable
    public func index(after i: Index) -> Index {
        Index(inner.index(after: i.inner))
    }

    @inlinable
    public subscript(position: Index) -> Element { inner[position.inner] }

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

extension InterspersedSequence: Swift::BidirectionalCollection
where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        Index(inner.index(before: i.inner))
    }
}

extension InterspersedSequence: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension InterspersedSequence: Swift::LazySequenceProtocol where Base: Swift::LazySequenceProtocol {}

extension InterspersedSequence: Swift::LazyCollectionProtocol
where Base: Swift::LazySequenceProtocol & Swift::Collection {}
