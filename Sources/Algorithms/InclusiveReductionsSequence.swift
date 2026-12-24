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

public struct InclusiveReductionsSequence<Base: Swift::Sequence> {
    @usableFromInline
    internal let inner: Sequence.Scan<Base, Base.Element>

    @inlinable
    internal init(inner: Sequence.Scan<Base, Base.Element>) {
        self.inner = inner
    }
}

extension InclusiveReductionsSequence: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(inner: inner.makeIterator())
    }
}

extension InclusiveReductionsSequence: Swift::Collection where Base: Swift::Collection {
    @inlinable
    public var startIndex: Index { Index(inner.startIndex) }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex) }

    @inlinable
    public func index(after index: Index) -> Index {
        Index(inner.index(after: index.inner))
    }

    @inlinable
    public subscript(index: Index) -> Base.Element { inner[index.inner] }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        inner.distance(from: start.inner, to: end.inner)
    }
}

extension InclusiveReductionsSequence: Swift::LazySequenceProtocol {}

extension InclusiveReductionsSequence: Swift::LazyCollectionProtocol where Base: Swift::Collection {}
