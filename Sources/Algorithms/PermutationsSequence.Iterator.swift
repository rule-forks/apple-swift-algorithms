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

extension PermutationsSequence {
    public struct Iterator: Swift::IteratorProtocol {
        @usableFromInline
        internal var inner: Collection.Permutations<Base>.Iterator

        @inlinable
        internal init(inner: Collection.Permutations<Base>.Iterator) {
            self.inner = inner
        }
    }
}

extension PermutationsSequence.Iterator {
    @inlinable
    public mutating func next() -> [Base.Element]? {
        inner.next()
    }
}
