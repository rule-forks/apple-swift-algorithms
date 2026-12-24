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

public import Sequence

extension Chain2Sequence where Base1: Swift::Collection, Base2: Swift::Collection {
    public struct Index: Swift::Comparable {
        @usableFromInline
        internal let inner: Sequence.Concatenation<Base1, Base2>.Index

        @inlinable
        internal init(_ inner: Sequence.Concatenation<Base1, Base2>.Index) {
            self.inner = inner
        }

        @inlinable
        internal init(first i: Base1.Index) {
            self.init(.first(i))
        }

        @inlinable
        internal init(second i: Base2.Index) {
            self.init(.second(i))
        }

        @inlinable
        public static func < (lhs: Index, rhs: Index) -> Bool { lhs.inner < rhs.inner }
    }
}
