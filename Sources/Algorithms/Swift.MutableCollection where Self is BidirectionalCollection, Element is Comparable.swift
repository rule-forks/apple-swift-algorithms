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

extension Swift::MutableCollection where Self: Swift::BidirectionalCollection, Element: Swift::Comparable {
    internal mutating func nextPermutation() -> Bool {
        guard let last = indices.last, last != startIndex else { return false }
        var pivot = last
        repeat {
            let next = pivot
            formIndex(before: &pivot)
            if self[pivot] < self[next] {
                if let successor = lastIndex(where: { self[pivot] < $0 }) { swapAt(pivot, successor) }
                reverse(subrange: next..<endIndex)
                return true
            }
        } while pivot != startIndex
        reverse()
        return false
    }
}
