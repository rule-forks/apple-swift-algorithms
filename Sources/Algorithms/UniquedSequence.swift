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

public struct UniquedSequence<Base: Swift::Sequence, Subject: Swift::Hashable> {
    @usableFromInline
    internal let inner: Sequence.Unique<Base, Subject>

    @inlinable
    internal init(base: Base, projection: @escaping (Base.Element) -> Subject) {
        self.inner = Sequence.Unique(base: base, subject: projection)
    }
}

extension UniquedSequence: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(inner: inner.makeIterator())
    }
}

extension UniquedSequence: Swift::LazySequenceProtocol where Base: Swift::LazySequenceProtocol {}
