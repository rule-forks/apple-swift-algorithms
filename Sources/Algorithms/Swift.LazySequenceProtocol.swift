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

public import Sequence

extension Swift::LazySequenceProtocol {
    @inlinable
    public func reductions<Result>(
        _ initial: Result,
        _ transform: @escaping (Result, Element) -> Result
    ) -> ExclusiveReductionsSequence<Elements, Result> {
        reductions(into: initial) { $0 = transform($0, $1) }
    }

    @inlinable
    public func reductions<Result>(
        into initial: Result,
        _ transform: @escaping (inout Result, Element) -> Void
    ) -> ExclusiveReductionsSequence<Elements, Result> {
        ExclusiveReductionsSequence(inner: Sequence.Scan(base: elements, initial: initial, step: transform))
    }
}

extension Swift::LazySequenceProtocol {
    @inlinable
    public func reductions(
        _ transform: @escaping (Element, Element) -> Element
    ) -> InclusiveReductionsSequence<Elements> {
        InclusiveReductionsSequence(inner: Sequence.Scan(base: elements) { $0 = transform($0, $1) })
    }
}

extension Swift::LazySequenceProtocol {
    @available(*, deprecated, message: "Use reductions(_:_:) instead.")
    @inlinable
    public func scan<Result>(
        _ initial: Result,
        _ transform: @escaping (Result, Element) -> Result
    ) -> ExclusiveReductionsSequence<Elements, Result> {
        reductions(initial, transform)
    }

    @available(*, deprecated, message: "Use reductions(into:_:) instead.")
    @inlinable
    public func scan<Result>(
        into initial: Result,
        _ transform: @escaping (inout Result, Element) -> Void
    ) -> ExclusiveReductionsSequence<Elements, Result> {
        reductions(into: initial, transform)
    }
}

extension Swift::LazySequenceProtocol {
    @available(*, deprecated, message: "Use reductions(_:) instead.")
    @inlinable
    public func scan(
        _ transform: @escaping (Element, Element) -> Element
    ) -> InclusiveReductionsSequence<Elements> {
        reductions(transform)
    }
}

extension Swift::LazySequenceProtocol {
    @inlinable
    public func split(
        maxSplits: Int = Int.max,
        omittingEmptySubsequences: Bool = true,
        whereSeparator isSeparator: @escaping (Element) -> Bool
    ) -> SplitSequence<Elements> {
        SplitSequence(
            base: elements,
            maxSplits: maxSplits,
            omittingEmptySubsequences: omittingEmptySubsequences,
            whereSeparator: isSeparator
        )
    }
}

extension Swift::LazySequenceProtocol {
    @inlinable
    public func uniqued<Subject: Hashable>(
        on projection: @escaping (Element) -> Subject
    ) -> UniquedSequence<Self, Subject> {
        UniquedSequence(base: self, projection: projection)
    }
}

extension Swift::LazySequenceProtocol {
    internal func interspersedMap<Result>(
        _ transform: @escaping (Element) -> Result,
        with separator: @escaping (Element, Element) -> Result
    ) -> some Swift::LazySequenceProtocol {
        elements.lazy.map { CollectionOfOne(InterspersedPart.element($0)) }
            .joined(by: { InterspersedPart.between($0, $1) })
            .map { $0.map(transform, with: separator) }
    }
}
