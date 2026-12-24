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

public import Collection

extension Swift::LazySequenceProtocol where Self: Swift::Collection, Elements: Swift::Collection {
    @inlinable
    public func chunked(
        by belongInSameGroup: @escaping (Element, Element) -> Bool
    ) -> ChunkedByCollection<Elements, Element> {
        ChunkedByCollection(inner: Collection.Runs(base: elements, where: belongInSameGroup))
    }

    @inlinable
    public func chunked<Subject>(
        on projection: @escaping (Element) -> Subject
    ) -> ChunkedOnCollection<Elements, Subject> {
        ChunkedOnCollection(base: elements, projection: projection)
    }
}

extension Swift::LazySequenceProtocol where Self: Swift::Collection, Elements: Swift::Collection {
    @inlinable
    public func split(
        maxSplits: Int = Int.max,
        omittingEmptySubsequences: Bool = true,
        whereSeparator isSeparator: @escaping (Element) -> Bool
    ) -> SplitCollection<Elements> {
        SplitCollection(
            base: elements,
            maxSplits: maxSplits,
            omittingEmptySubsequences: omittingEmptySubsequences,
            whereSeparator: isSeparator
        )
    }
}
