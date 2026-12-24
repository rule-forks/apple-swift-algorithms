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

public struct CompactedSequence<Base: Swift::Sequence, Element>: Swift::Sequence
where Base.Element == Element? {

    @usableFromInline
    internal let inner: Inner

    @inlinable
    internal init(base: Base) {
        self.inner = base.lazy.compactMap { $0 }
    }
}

extension CompactedSequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(inner: inner.makeIterator())
    }
}

extension CompactedSequence: Swift::LazySequenceProtocol where Base: Swift::LazySequenceProtocol {}

extension CompactedSequence {
    @usableFromInline
    internal typealias Inner = LazyMapSequence<LazyFilterSequence<LazyMapSequence<Base, Element?>>, Element>
}
