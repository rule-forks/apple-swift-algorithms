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

public struct SplitCollection<Base: Swift::Collection> {
    @usableFromInline
    internal let inner: Collection.Split<Base>

    @inlinable
    internal init(
        base: Base,
        maxSplits: Int,
        omittingEmptySubsequences: Bool,
        whereSeparator isSeparator: @escaping (Base.Element) -> Bool
    ) {
        precondition(maxSplits >= 0, "Must take zero or more splits")
        self.inner = Collection.Split(
            base: base,
            limit: Cardinal(UInt(maxSplits)),
            omitting: omittingEmptySubsequences ? .empty : .nothing,
            where: isSeparator
        )
    }
}

extension SplitCollection: Swift::Collection {
    @inlinable
    public var startIndex: Index {
        inner.isEmpty ? endIndex : Index(inner.startIndex, position: 0)
    }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex, position: .max) }

    @inlinable
    public func index(after i: Index) -> Index {
        let next = inner.index(after: i.inner)
        return next == inner.endIndex ? endIndex : Index(next, position: i.position + 1)
    }

    @inlinable
    public subscript(position: Index) -> Base.SubSequence { inner[position.inner] }
}

extension SplitCollection: Swift::LazyCollectionProtocol {}
