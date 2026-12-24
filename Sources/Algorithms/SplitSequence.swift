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

public import Cardinal
public import Sequence

public struct SplitSequence<Base: Swift::Sequence> {
    @usableFromInline
    internal let inner: Sequence.Split<Base>

    @inlinable
    internal init(
        base: Base,
        maxSplits: Int,
        omittingEmptySubsequences: Bool,
        whereSeparator isSeparator: @escaping (Base.Element) -> Bool
    ) {
        precondition(maxSplits >= 0, "Must take zero or more splits")
        self.inner = Sequence.Split(
            base: base,
            limit: Cardinal(UInt(maxSplits)),
            omitting: omittingEmptySubsequences ? .empty : .nothing,
            where: isSeparator
        )
    }
}

extension SplitSequence: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(inner: inner.makeIterator())
    }
}

extension SplitSequence: Swift::LazySequenceProtocol {}
