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

extension AdjacentPairsCollection {
    public struct Index: Swift::Comparable {
        @usableFromInline
        internal let inner: Collection::Collection.Place<Base.Index>

        @inlinable
        internal init(_ inner: Collection::Collection.Place<Base.Index>) {
            self.inner = inner
        }

        @inlinable
        public static func == (lhs: Index, rhs: Index) -> Bool { lhs.inner == rhs.inner }

        @inlinable
        public static func < (lhs: Index, rhs: Index) -> Bool { lhs.inner < rhs.inner }
    }
}

extension AdjacentPairsCollection.Index: Swift::Hashable where Base.Index: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(inner)
    }
}
