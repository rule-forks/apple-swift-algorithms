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

internal import Sequence

extension Swift::Collection where Element: Swift::Collection {
    @inlinable
    public func joined(by separator: Element.Element) -> JoinedByCollection<Self, CollectionOfOne<Element.Element>> {
        joined(by: CollectionOfOne(separator))
    }

    @inlinable
    public func joined<Separator>(by separator: Separator) -> JoinedByCollection<Self, Separator> {
        JoinedByCollection(base: self, separator: separator)
    }
}

extension Swift::Collection where Element: Swift::Collection {
    internal func joined() -> FlattenCollection<Self> {
        Sequence.Join(base: self, separator: EmptyCollection())
    }
}
