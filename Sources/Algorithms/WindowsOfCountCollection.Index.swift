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

extension WindowsOfCountCollection {
    public struct Index: Swift::Comparable {
        @usableFromInline
        internal let inner: Collection.Place<Base.Index>

        @inlinable
        internal init(_ inner: Collection.Place<Base.Index>) {
            self.inner = inner
        }

        @inlinable
        internal init(lowerBound: Base.Index, upperBound: Base.Index) {
            self.init(Collection.Place(lowerBound < upperBound ? lowerBound..<upperBound : nil))
        }

        @inlinable
        public static func == (lhs: Index, rhs: Index) -> Bool { lhs.inner == rhs.inner }

        @inlinable
        public static func < (lhs: Index, rhs: Index) -> Bool { lhs.inner < rhs.inner }
    }
}

extension WindowsOfCountCollection.Index: Swift::Hashable where Base.Index: Swift::Hashable {}
