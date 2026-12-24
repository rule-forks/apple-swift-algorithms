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

extension Swift::Collection where Element: Swift::Hashable {
    @inlinable
    public func uniquePermutations(ofCount k: Int? = nil) -> UniquePermutationsSequence<Self> {
        UniquePermutationsSequence(self, k.map { $0..<($0 + 1) })
    }

    @inlinable
    public func uniquePermutations<R: RangeExpression>(
        ofCount kRange: R
    ) -> UniquePermutationsSequence<Self> where R.Bound == Int {
        UniquePermutationsSequence(self, kRange)
    }
}
