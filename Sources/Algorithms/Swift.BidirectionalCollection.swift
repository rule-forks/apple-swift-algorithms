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

extension Swift::BidirectionalCollection {
    @inlinable
    public func suffix(while predicate: (Element) throws -> Bool) rethrows -> SubSequence {
        self[try index(ofSuffix: predicate)...]
    }
}

extension Swift::BidirectionalCollection {
    @inlinable
    public func startOfSuffix(while predicate: (Element) throws -> Bool) rethrows -> Index {
        try index(ofSuffix: predicate)
    }
}

extension Swift::BidirectionalCollection {
    @inlinable
    public func trimming(while predicate: (Element) throws -> Bool) rethrows -> SubSequence {
        try trimmingPrefix(while: predicate).trimmingSuffix(while: predicate)
    }

    @inlinable
    public func trimmingSuffix(while predicate: (Element) throws -> Bool) rethrows -> SubSequence {
        try trimming(suffix: predicate)
    }
}
