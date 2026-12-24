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

public struct Product2Sequence<Base1: Swift::Sequence, Base2: Swift::Collection> {
    @usableFromInline
    internal let base1: Base1
    @usableFromInline
    internal let base2: Base2

    @inlinable
    internal init(_ base1: Base1, _ base2: Base2) {
        self.base1 = base1
        self.base2 = base2
    }
}

extension Product2Sequence {
    @inlinable
    internal var inner: Collection.Product<Base1, Base2> {
        Collection.Product(base1, base2)
    }
}

extension Product2Sequence: Swift::Sequence {
    public typealias Element = (Base1.Element, Base2.Element)

    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(inner: inner.makeIterator())
    }
}

extension Product2Sequence: Swift::Collection where Base1: Swift::Collection {
    @inlinable
    public var count: Int { inner.count }

    @inlinable
    public var startIndex: Index { Index(inner.startIndex) }

    @inlinable
    public var endIndex: Index { Index(inner.endIndex) }

    @inlinable
    public func index(after i: Index) -> Index {
        Index(inner.index(after: i.inner))
    }

    @inlinable
    public subscript(position: Index) -> (Base1.Element, Base2.Element) { inner[position.inner] }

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

extension Product2Sequence: Swift::BidirectionalCollection
where Base1: Swift::BidirectionalCollection, Base2: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        Index(inner.index(before: i.inner))
    }
}

extension Product2Sequence: Swift::RandomAccessCollection
where Base1: Swift::RandomAccessCollection, Base2: Swift::RandomAccessCollection {}

@inlinable
public func product<Base1: Swift::Sequence, Base2: Swift::Collection>(
    _ s1: Base1,
    _ s2: Base2
) -> Product2Sequence<Base1, Base2> {
    Product2Sequence(s1, s2)
}
