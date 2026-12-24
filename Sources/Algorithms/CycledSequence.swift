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

public struct CycledSequence<Base: Swift::Collection> {
    @usableFromInline
    internal let inner: Sequence.Repetition<Base>

    @inlinable
    internal init(base: Base) {
        self.inner = Sequence.Repetition(base: base, count: Cardinal(UInt.max))
    }
}

extension CycledSequence: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(inner: inner.makeIterator())
    }
}

extension CycledSequence: Swift::LazySequenceProtocol where Base: Swift::LazySequenceProtocol {}
