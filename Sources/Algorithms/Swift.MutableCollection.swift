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

public import Standard_Library_Extensions

extension Swift::MutableCollection {
    @inlinable
    public mutating func stablePartition(
        subrange: Range<Index>,
        by belongsInSecondPartition: (Element) throws -> Bool
    ) rethrows -> Index {
        try separate(in: subrange, where: belongsInSecondPartition)
    }

    @inlinable
    public mutating func stablePartition(
        by belongsInSecondPartition: (Element) throws -> Bool
    ) rethrows -> Index {
        try separate(where: belongsInSecondPartition)
    }
}

extension Swift::MutableCollection {
    @inlinable
    public mutating func partition(
        subrange: Range<Index>,
        by belongsInSecondPartition: (Element) throws -> Bool
    ) rethrows -> Index {
        try partition(in: subrange, where: belongsInSecondPartition)
    }
}

extension Swift::MutableCollection {
    @inlinable
    @discardableResult
    public mutating func rotate(subrange: Range<Index>, toStartAt newStart: Index) -> Index {
        rotate(in: subrange, to: newStart)
    }

    @inlinable
    @discardableResult
    public mutating func rotate(toStartAt newStart: Index) -> Index {
        rotate(to: newStart)
    }
}
