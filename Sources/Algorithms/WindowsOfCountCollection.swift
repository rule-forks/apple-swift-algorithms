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
public import Collection

public struct WindowsOfCountCollection<Base: Swift::Collection> {
    @usableFromInline
    internal let base: Base
    @usableFromInline
    internal let windowSize: Int
    @usableFromInline
    internal let inner: Collection.Windows<Base>

    @inlinable
    internal init(base: Base, windowSize: Int) {
        guard windowSize > 0, let inner = Collection.Windows(base: base, size: Cardinal(UInt(windowSize))) else {
            preconditionFailure("Windows size must be greater than zero")
        }
        self.base = base
        self.windowSize = windowSize
        self.inner = inner
    }
}

extension WindowsOfCountCollection: Swift::Collection {
    @inlinable
    public var startIndex: Index { Index(inner.startIndex) }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex) }

    @inlinable
    public func index(after index: Index) -> Index {
        Index(inner.index(after: index.inner))
    }

    @inlinable
    public subscript(index: Index) -> Base.SubSequence { inner[index.inner] }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int) -> Index {
        Index(inner.index(i.inner, offsetBy: distance))
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int, limitedBy limit: Index) -> Index? {
        inner.index(i.inner, offsetBy: distance, limitedBy: limit.inner).map(Index.init)
    }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        inner.distance(from: start.inner, to: end.inner)
    }
}

extension WindowsOfCountCollection: Swift::BidirectionalCollection
where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before index: Index) -> Index {
        Index(inner.index(before: index.inner))
    }
}

extension WindowsOfCountCollection: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension WindowsOfCountCollection: Swift::LazySequenceProtocol, Swift::LazyCollectionProtocol
where Base: Swift::LazySequenceProtocol {}
