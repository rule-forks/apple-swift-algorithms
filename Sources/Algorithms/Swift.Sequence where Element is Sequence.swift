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

extension Swift::Sequence where Element: Swift::Sequence {
    @inlinable
    public func joined(by separator: Element.Element) -> JoinedBySequence<Self, CollectionOfOne<Element.Element>> {
        joined(by: CollectionOfOne(separator))
    }

    @inlinable
    public func joined<Separator>(by separator: Separator) -> JoinedBySequence<Self, Separator>
    where Separator: Swift::Collection, Separator.Element == Element.Element {
        JoinedBySequence(base: self, separator: separator)
    }

    @inlinable
    public func joined(
        by separator: (Element, Element) throws -> Element.Element
    ) rethrows -> [Element.Element] {
        try joined(by: { CollectionOfOne(try separator($0, $1)) })
    }

    @inlinable
    public func joined<Separator>(
        by separator: (Element, Element) throws -> Separator
    ) rethrows -> [Element.Element]
    where Separator: Swift::Sequence, Separator.Element == Element.Element {
        var iterator = makeIterator()
        guard var previous = iterator.next() else { return [] }
        var result = Array(previous)
        while let next = iterator.next() {
            result.append(contentsOf: try separator(previous, next))
            result.append(contentsOf: next)
            previous = next
        }
        return result
    }
}
