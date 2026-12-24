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

extension Swift::Sequence where Element: Swift::Comparable {
    @inlinable
    public func min(count: Int) -> [Element] {
        min(count: count, sortedBy: <)
    }

    @inlinable
    public func max(count: Int) -> [Element] {
        max(count: count, sortedBy: <)
    }
}

extension Swift::Sequence where Element: Swift::Comparable {
    @inlinable
    public func minAndMax() -> (min: Element, max: Element)? {
        minAndMax(by: <)
    }
}
