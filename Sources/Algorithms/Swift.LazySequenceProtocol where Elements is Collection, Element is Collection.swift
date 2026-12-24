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

extension Swift::LazySequenceProtocol where Elements: Swift::Collection, Element: Swift::Collection {
    @inlinable
    public func joined(
        by separator: @escaping (Element, Element) -> Element.Element
    ) -> JoinedByClosureCollection<Elements, CollectionOfOne<Element.Element>> {
        joined(by: { CollectionOfOne(separator($0, $1)) })
    }

    @inlinable
    public func joined<Separator>(
        by separator: @escaping (Element, Element) -> Separator
    ) -> JoinedByClosureCollection<Elements, Separator> {
        JoinedByClosureCollection(base: elements, separator: separator)
    }
}
