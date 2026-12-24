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

extension SplitCollection {
    public struct Index: Swift::Comparable {
        @usableFromInline
        internal let inner: Collection.Split<Base>.Index
        @usableFromInline
        internal let position: Int

        @inlinable
        internal init(_ inner: Collection.Split<Base>.Index, position: Int) {
            self.inner = inner
            self.position = position
        }

        @inlinable
        public static func == (lhs: Index, rhs: Index) -> Bool { lhs.position == rhs.position }

        @inlinable
        public static func < (lhs: Index, rhs: Index) -> Bool { lhs.position < rhs.position }
    }
}

extension SplitCollection.Index: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(position)
    }
}
