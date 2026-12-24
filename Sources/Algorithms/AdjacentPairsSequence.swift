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

public struct AdjacentPairsSequence<Base: Swift::Sequence> {
    @usableFromInline
    internal let inner: Collection.Pairs<Base>
    @usableFromInline
    internal let base: Base

    @inlinable
    internal init(base: Base) {
        self.inner = Collection.Pairs(base: base)
        self.base = base
    }
}

extension AdjacentPairsSequence: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(inner: inner.makeIterator())
    }

    @inlinable
    public var underestimatedCount: Int {
        Swift::max(0, base.underestimatedCount - 1)
    }
}

extension AdjacentPairsSequence: Swift::LazySequenceProtocol where Base: Swift::LazySequenceProtocol {}
