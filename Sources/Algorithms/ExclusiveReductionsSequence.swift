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

public struct ExclusiveReductionsSequence<Base: Swift::Sequence, Result> {
    @usableFromInline
    internal let inner: Sequence.Scan<Base, Result>

    @inlinable
    internal init(inner: Sequence.Scan<Base, Result>) {
        self.inner = inner
    }
}

extension ExclusiveReductionsSequence: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(inner: inner.makeIterator())
    }
}

extension ExclusiveReductionsSequence: Swift::Collection where Base: Swift::Collection {
    @inlinable
    public var startIndex: Index { Index(inner.startIndex) }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex) }

    @inlinable
    public func index(after index: Index) -> Index {
        Index(inner.index(after: index.inner))
    }

    @inlinable
    public subscript(position: Index) -> Result { inner[position.inner] }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        inner.distance(from: start.inner, to: end.inner)
    }
}

extension ExclusiveReductionsSequence: Swift::LazySequenceProtocol {}

extension ExclusiveReductionsSequence: Swift::LazyCollectionProtocol where Base: Swift::Collection {}
