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

extension AdjacentPairsSequence {
    public struct Iterator {
        @usableFromInline
        internal var inner: Collection.Pairs<Base>.Iterator

        @inlinable
        internal init(inner: Collection.Pairs<Base>.Iterator) {
            self.inner = inner
        }
    }
}

extension AdjacentPairsSequence.Iterator: Swift::IteratorProtocol {
    public typealias Element = (Base.Element, Base.Element)

    @inlinable
    public mutating func next() -> Element? {
        inner.next()
    }
}
