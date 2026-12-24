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

public struct ChunkedByCollection<Base: Swift::Collection, Subject> {
    @usableFromInline
    internal let inner: Collection.Runs<Base>

    @inlinable
    internal init(inner: Collection.Runs<Base>) {
        self.inner = inner
    }
}

extension ChunkedByCollection: Swift::Collection {
    @inlinable
    public var startIndex: Index { Index(inner.startIndex) }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex) }

    @inlinable
    public func index(after i: Index) -> Index {
        Index(inner.index(after: i.inner))
    }

    @inlinable
    public subscript(position: Index) -> Base.SubSequence { inner[position.inner] }
}

extension ChunkedByCollection: Swift::BidirectionalCollection
where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        Index(inner.index(before: i.inner))
    }
}

extension ChunkedByCollection: Swift::LazyCollectionProtocol {}
