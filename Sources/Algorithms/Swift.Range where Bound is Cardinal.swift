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

public import Cardinal

extension Swift::Range where Bound == Cardinal {
    @inlinable
    internal init(counts: some RangeExpression<Int>) {
        let range = counts.relative(to: 0 ..< .max).clamped(to: 0 ..< .max)
        self = Cardinal(UInt(range.lowerBound))..<Cardinal(UInt(range.upperBound))
    }
}
