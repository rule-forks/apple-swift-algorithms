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

public struct IndexedCollection<Base: Swift::Collection> {
    @usableFromInline
    internal let base: Base

    @inlinable
    internal init(base: Base) {
        self.base = base
    }
}

extension IndexedCollection: Swift::Collection {
    public typealias Element = (index: Base.Index, element: Base.Element)

    @inlinable
    public var startIndex: Base.Index { base.startIndex }

    @inlinable
    public var endIndex: Base.Index { base.endIndex }

    @inlinable
    public subscript(position: Base.Index) -> Element {
        (index: position, element: base[position])
    }

    @inlinable
    public func index(after i: Base.Index) -> Base.Index {
        base.index(after: i)
    }

    @inlinable
    public func index(_ i: Base.Index, offsetBy distance: Int) -> Base.Index {
        base.index(i, offsetBy: distance)
    }

    @inlinable
    public func index(_ i: Base.Index, offsetBy distance: Int, limitedBy limit: Base.Index) -> Base.Index? {
        base.index(i, offsetBy: distance, limitedBy: limit)
    }

    @inlinable
    public func distance(from start: Base.Index, to end: Base.Index) -> Int {
        base.distance(from: start, to: end)
    }

    @inlinable
    public var indices: Base.Indices { base.indices }
}

extension IndexedCollection: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Base.Index) -> Base.Index {
        base.index(before: i)
    }
}

extension IndexedCollection: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension IndexedCollection: Swift::LazySequenceProtocol, Swift::LazyCollectionProtocol
where Base: Swift::LazySequenceProtocol {}
