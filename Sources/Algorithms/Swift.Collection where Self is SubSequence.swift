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

extension Swift::Collection where Self == Self.SubSequence {
    @inlinable
    public mutating func trimPrefix(while predicate: (Element) throws -> Bool) rethrows {
        self = try trimmingPrefix(while: predicate)
    }
}
