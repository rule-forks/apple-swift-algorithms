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

extension Product2Sequence where Base1: Swift::Collection {
    public struct Index: Swift::Comparable {
        @usableFromInline
        internal let inner: Collection.Product<Base1, Base2>.Index

        @inlinable
        internal init(_ inner: Collection.Product<Base1, Base2>.Index) {
            self.inner = inner
        }

        @inlinable
        internal init(i1: Base1.Index, i2: Base2.Index) {
            self.init(Collection.Product<Base1, Base2>.Index(first: i1, second: i2))
        }

        @inlinable
        public static func < (lhs: Index, rhs: Index) -> Bool { lhs.inner < rhs.inner }
    }
}

extension Product2Sequence.Index: Swift::Hashable
where Base1.Index: Swift::Hashable, Base2.Index: Swift::Hashable {}
