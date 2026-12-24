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

public struct ChunkedOnCollection<Base: Swift::Collection, Subject: Swift::Equatable> {
    @usableFromInline
    internal let inner: Collection.Runs<Base>.Projected<Subject>

    @inlinable
    internal init(base: Base, projection: @escaping (Base.Element) -> Subject) {
        self.inner = Collection.Runs<Base>.Projected(base: base, by: projection)
    }
}

extension ChunkedOnCollection: Swift::Collection {
    public typealias Index = ChunkedByCollection<Base, Subject>.Index

    @inlinable
    public var startIndex: Index { Index(inner.startIndex) }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex) }

    @inlinable
    public func index(after i: Index) -> Index {
        Index(inner.index(after: i.inner))
    }

    @inlinable
    public subscript(position: Index) -> (Subject, Base.SubSequence) { inner[position.inner] }
}

extension ChunkedOnCollection: Swift::BidirectionalCollection
where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        Index(inner.index(before: i.inner))
    }
}

extension ChunkedOnCollection: Swift::LazyCollectionProtocol {}
