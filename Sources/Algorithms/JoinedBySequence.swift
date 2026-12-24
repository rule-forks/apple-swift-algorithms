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

public struct JoinedBySequence<Base: Swift::Sequence, Separator: Swift::Sequence>
where Base.Element: Swift::Sequence, Base.Element.Element == Separator.Element {
    @usableFromInline
    internal let inner: Sequence.Join<Base, Separator>

    @inlinable
    internal init(base: Base, separator: Separator) {
        self.inner = Sequence.Join(base: base, separator: separator)
    }
}

extension JoinedBySequence: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(inner: inner.makeIterator())
    }
}

extension JoinedBySequence: Swift::LazySequenceProtocol where Base: Swift::LazySequenceProtocol {}
