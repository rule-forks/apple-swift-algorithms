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

public struct StridingSequence<Base: Swift::Sequence> {
    @usableFromInline
    internal let base: Base
    @usableFromInline
    internal let stride: Int
    @usableFromInline
    internal let inner: Sequence.Strided<Base>

    @inlinable
    internal init(base: Base, stride: Int) {
        guard stride > 0, let inner = Sequence.Strided(base: base, step: Cardinal(UInt(stride))) else {
            preconditionFailure("Stride must be greater than zero")
        }
        self.base = base
        self.stride = stride
        self.inner = inner
    }
}

extension StridingSequence {
    @inlinable
    public func striding(by step: Int) -> Self {
        Self(base: base, stride: stride * step)
    }
}

extension StridingSequence: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(inner: inner.makeIterator())
    }
}

extension StridingSequence: Swift::LazySequenceProtocol where Base: Swift::LazySequenceProtocol {}
