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

public struct CombinationsSequence<Base: Swift::Collection> {
    @usableFromInline
    internal let inner: Collection.Combinations<Base>

    @inlinable
    internal init<R: RangeExpression>(_ base: Base, kRange: R) where R.Bound == Int {
        self.inner = Collection.Combinations(base: base, sizes: Swift::Range(counts: kRange))
    }
}

extension CombinationsSequence {
    @inlinable
    public var count: Int {
        guard let total = inner.total, let count = Int(exactly: total) else {
            preconditionFailure("The number of combinations does not fit in an Int")
        }
        return count
    }

    @inlinable
    public var underestimatedCount: Int { count }
}

extension CombinationsSequence: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(inner: inner.makeIterator())
    }
}

extension CombinationsSequence: Swift::LazySequenceProtocol where Base: Swift::LazySequenceProtocol {}
