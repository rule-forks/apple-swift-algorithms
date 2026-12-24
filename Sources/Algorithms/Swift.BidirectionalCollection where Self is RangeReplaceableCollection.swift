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

extension Swift::BidirectionalCollection where Self: Swift::RangeReplaceableCollection {
    @inlinable
    @_disfavoredOverload
    public mutating func trim(while predicate: (Element) throws -> Bool) rethrows {
        try trimSuffix(while: predicate)
        try trimPrefix(while: predicate)
    }

    @inlinable
    @_disfavoredOverload
    public mutating func trimSuffix(while predicate: (Element) throws -> Bool) rethrows {
        removeSubrange(try index(ofSuffix: predicate)...)
    }
}
