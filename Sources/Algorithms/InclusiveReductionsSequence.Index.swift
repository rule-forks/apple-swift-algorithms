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

extension InclusiveReductionsSequence where Base: Swift::Collection {
    public struct Index: Swift::Comparable {
        @usableFromInline
        internal let inner: Sequence.Scan<Base, Base.Element>.Index

        @inlinable
        internal init(_ inner: Sequence.Scan<Base, Base.Element>.Index) {
            self.inner = inner
        }
    }
}

extension InclusiveReductionsSequence.Index {
    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.inner == rhs.inner }

    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.inner < rhs.inner }
}

extension InclusiveReductionsSequence.Index: Swift::Hashable where Base.Index: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(inner)
    }
}
