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

extension Swift::MutableCollection where Self: Swift::BidirectionalCollection {
    @inlinable
    public mutating func partition(
        subrange: Range<Index>,
        by belongsInSecondPartition: (Element) throws -> Bool
    ) rethrows -> Index {
        var low = subrange.lowerBound
        var high = subrange.upperBound
        while true {
            while low < high, try !belongsInSecondPartition(self[low]) {
                formIndex(after: &low)
            }
            guard low < high else { return low }
            formIndex(before: &high)
            while low < high, try belongsInSecondPartition(self[high]) {
                formIndex(before: &high)
            }
            guard low < high else { return low }
            swapAt(low, high)
            formIndex(after: &low)
        }
    }
}

extension Swift::MutableCollection where Self: Swift::BidirectionalCollection {
    @inlinable
    public mutating func reverse(subrange: Range<Index>) {
        reverse(in: subrange)
    }
}

extension Swift::MutableCollection where Self: Swift::BidirectionalCollection {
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

extension Swift::MutableCollection where Self: Swift::BidirectionalCollection {
    internal mutating func _reverse(subrange: Range<Index>, until limit: Index) -> (Index, Index) {
        var lower = subrange.lowerBound
        var upper = subrange.upperBound
        while lower != limit && upper != limit {
            formIndex(before: &upper)
            swapAt(lower, upper)
            formIndex(after: &lower)
        }
        return (lower, upper)
    }
}
