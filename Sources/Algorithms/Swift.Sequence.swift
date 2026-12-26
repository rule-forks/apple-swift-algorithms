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
public import Sequence
public import Standard_Library_Extensions

extension Swift::Sequence {
    @inlinable
    public func adjacentPairs() -> AdjacentPairsSequence<Self> {
        AdjacentPairsSequence(base: self)
    }
}

extension Swift::Sequence {
    @inlinable
    public func compacted<Unwrapped>() -> CompactedSequence<Self, Unwrapped>
    where Element == Unwrapped? {
        CompactedSequence(base: self)
    }
}

extension Swift::Sequence {
    @inlinable
    public func firstNonNil<Result>(
        _ transform: (Element) throws -> Result?
    ) rethrows -> Result? {
        try first(unwrapping: transform)
    }
}

extension Swift::Sequence {
    @inlinable
    public func grouped<GroupKey>(by keyForValue: (Element) throws -> GroupKey) rethrows -> [GroupKey: [Element]] {
        try Dictionary(grouping: self, by: keyForValue)
    }
}

extension Swift::Sequence {
    @inlinable
    public func interspersed(with separator: Element) -> InterspersedSequence<Self> {
        InterspersedSequence(base: self, separator: separator)
    }
}

extension Swift::Sequence {
    @inlinable
    public func keyed<Key>(
        by keyForValue: (Element) throws -> Key
    ) rethrows -> [Key: Element] {
        try keyed(by: keyForValue, resolvingConflictsWith: { _, _, new in new })
    }

    @inlinable
    public func keyed<Key>(
        by keyForValue: (Element) throws -> Key,
        resolvingConflictsWith resolve: (Key, Element, Element) throws -> Element
    ) rethrows -> [Key: Element] {
        var result: [Key: Element] = [:]
        for element in self {
            let key = try keyForValue(element)
            result[key] = try result[key].map { try resolve(key, $0, element) } ?? element
        }
        return result
    }
}

extension Swift::Sequence {
    @inlinable
    public func min(
        count: Int,
        sortedBy areInIncreasingOrder: (Element, Element) throws -> Bool
    ) rethrows -> [Element] {
        try min(count: Cardinal(UInt(count)), by: areInIncreasingOrder)
    }

    @inlinable
    public func max(
        count: Int,
        sortedBy areInIncreasingOrder: (Element, Element) throws -> Bool
    ) rethrows -> [Element] {
        try max(count: Cardinal(UInt(count)), by: areInIncreasingOrder)
    }
}

extension Swift::Sequence {
    @inlinable
    public func minAndMax(
        by areInIncreasingOrder: (Element, Element) throws -> Bool
    ) rethrows -> (min: Element, max: Element)? {
        try extremes(by: areInIncreasingOrder)
    }
}

extension Swift::Sequence {
    @inlinable
    public func partitioned(
        by predicate: (Element) throws -> Bool
    ) rethrows -> (falseElements: [Element], trueElements: [Element]) {
        let parts = try partitioned(where: predicate)
        return (falseElements: parts.failing, trueElements: parts.satisfying)
    }
}

extension Swift::Sequence {
    @inlinable
    public func randomSample<G: RandomNumberGenerator>(count k: Int, using rng: inout G) -> [Element] {
        guard k > 0 else { return [] }
        var result: [Element] = []
        result.reserveCapacity(Swift.min(k, reservedSample))
        var iterator = makeIterator()
        while result.count < k, let element = iterator.next() {
            result.append(element)
        }
        var weight = 1.0
        while true {
            weight *= nextW(k: k, using: &rng)
            var offset = nextOffset(w: weight, using: &rng)
            while offset > 0, iterator.next() != nil {
                offset -= 1
            }
            guard let element = iterator.next() else { break }
            result[Int.random(in: 0..<result.count, using: &rng)] = element
        }
        result.shuffle(using: &rng)
        return result
    }

    @inlinable
    public func randomSample(count k: Int) -> [Element] {
        var generator = SystemRandomNumberGenerator()
        return randomSample(count: k, using: &generator)
    }
}

extension Swift::Sequence {
    @inlinable
    public func reductions<Result>(
        _ initial: Result,
        _ transform: (Result, Element) throws -> Result
    ) rethrows -> [Result] {
        try reductions(into: initial) { $0 = try transform($0, $1) }
    }

    @inlinable
    public func reductions<Result>(
        into initial: Result,
        _ transform: (inout Result, Element) throws -> Void
    ) rethrows -> [Result] {
        var current = initial
        var output: [Result] = []
        output.reserveCapacity(underestimatedCount + 1)
        output.append(current)
        for element in self {
            try transform(&current, element)
            output.append(current)
        }
        return output
    }
}

extension Swift::Sequence {
    @inlinable
    public func reductions(
        _ transform: (Element, Element) throws -> Element
    ) rethrows -> [Element] {
        var iterator = makeIterator()
        guard let initial = iterator.next() else { return [] }
        return try IteratorSequence(iterator).reductions(initial, transform)
    }
}

extension Swift::Sequence {
    @available(*, deprecated, message: "Use reductions(_:_:) instead.")
    @inlinable
    public func scan<Result>(
        _ initial: Result,
        _ transform: (Result, Element) throws -> Result
    ) rethrows -> [Result] {
        try reductions(initial, transform)
    }

    @available(*, deprecated, message: "Use reductions(into:_:) instead.")
    @inlinable
    public func scan<Result>(
        into initial: Result,
        _ transform: (inout Result, Element) throws -> Void
    ) rethrows -> [Result] {
        try reductions(into: initial, transform)
    }
}

extension Swift::Sequence {
    @available(*, deprecated, message: "Use reductions(_:) instead.")
    @inlinable
    public func scan(
        _ transform: (Element, Element) throws -> Element
    ) rethrows -> [Element] {
        try reductions(transform)
    }
}

extension Swift::Sequence {
    @inlinable
    public func striding(by step: Int) -> StridingSequence<Self> {
        StridingSequence(base: self, stride: step)
    }
}

extension Swift::Sequence {
    @inlinable
    public func uniqued<Subject: Hashable>(
        on projection: (Element) throws -> Subject
    ) rethrows -> [Element] {
        var seen: Set<Subject> = []
        return try filter { seen.insert(try projection($0)).inserted }
    }
}
