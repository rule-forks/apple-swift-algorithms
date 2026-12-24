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

public struct PermutationsSequence<Base: Swift::Collection> {
    @usableFromInline
    internal let inner: Collection.Permutations<Base>

    @inlinable
    internal init(inner: Collection.Permutations<Base>) {
        self.inner = inner
    }
}

extension PermutationsSequence {
    @inlinable
    public var count: Int {
        guard let total = inner.total, let count = Int(exactly: total) else {
            preconditionFailure("The number of permutations does not fit in an Int")
        }
        return count
    }
}

extension PermutationsSequence: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(inner: inner.makeIterator())
    }
}

extension PermutationsSequence: Swift::LazySequenceProtocol where Base: Swift::LazySequenceProtocol {}
