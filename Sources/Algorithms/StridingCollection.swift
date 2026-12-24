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

public struct StridingCollection<Base: Swift::Collection> {
    @usableFromInline
    internal let base: Base
    @usableFromInline
    internal let stride: Int
    @usableFromInline
    internal let inner: Collection.Strided<Base>

    @inlinable
    internal init(base: Base, stride: Int) {
        guard stride > 0, let inner = Collection.Strided(base: base, step: Cardinal(UInt(stride))) else {
            preconditionFailure("Stride must be greater than zero")
        }
        self.base = base
        self.stride = stride
        self.inner = inner
    }
}

extension StridingCollection {
    @inlinable
    public func striding(by step: Int) -> Self {
        Self(base: base, stride: stride * step)
    }
}

extension StridingCollection: Swift::Collection {
    @inlinable
    public var startIndex: Index { Index(inner.startIndex) }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex) }

    @inlinable
    public func index(after i: Index) -> Index {
        Index(inner.index(after: i.inner))
    }

    @inlinable
    public subscript(i: Index) -> Base.Element { inner[i.inner] }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int) -> Index {
        Index(inner.index(i.inner, offsetBy: distance))
    }

    @inlinable
    public func index(_ i: Index, offsetBy n: Int, limitedBy limit: Index) -> Index? {
        inner.index(i.inner, offsetBy: n, limitedBy: limit.inner).map(Index.init)
    }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        inner.distance(from: start.inner, to: end.inner)
    }

    @inlinable
    public var count: Int { inner.count }
}

extension StridingCollection: Swift::BidirectionalCollection
where Base: Swift::RandomAccessCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        Index(inner.index(before: i.inner))
    }
}

extension StridingCollection: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension StridingCollection: Swift::LazySequenceProtocol, Swift::LazyCollectionProtocol
where Base: Swift::LazySequenceProtocol {}
