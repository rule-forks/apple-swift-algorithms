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
public import Collection
public import Standard_Library_Extensions

extension Swift::Collection {
    @inlinable
    public func adjacentPairs() -> AdjacentPairsCollection<Self> {
        AdjacentPairsCollection(base: self)
    }
}

extension Swift::Collection {
    @inlinable
    public func chunked(
        by belongInSameGroup: (Element, Element) throws -> Bool
    ) rethrows -> [SubSequence] {
        guard var current = first else { return [] }
        var result: [SubSequence] = []
        var start = startIndex
        for (index, element) in indexed().dropFirst() {
            if try !belongInSameGroup(current, element) {
                result.append(self[start..<index])
                start = index
            }
            current = element
        }
        result.append(self[start...])
        return result
    }

    @inlinable
    public func chunked<Subject: Equatable>(
        on projection: (Element) throws -> Subject
    ) rethrows -> [(Subject, SubSequence)] {
        guard var subject = try first.map(projection) else { return [] }
        var result: [(Subject, SubSequence)] = []
        var start = startIndex
        for (index, element) in indexed().dropFirst() {
            let next = try projection(element)
            if subject != next {
                result.append((subject, self[start..<index]))
                start = index
                subject = next
            }
        }
        result.append((subject, self[start...]))
        return result
    }
}

extension Swift::Collection {
    @inlinable
    public func chunks(ofCount count: Int) -> ChunksOfCountCollection<Self> {
        guard count > 0, let pieces = Collection.Pieces(base: self, size: Cardinal(UInt(count))) else {
            preconditionFailure("Cannot chunk with count <= 0!")
        }
        return ChunksOfCountCollection(inner: pieces)
    }
}

extension Swift::Collection {
    @inlinable
    public func evenlyChunked(in count: Int) -> EvenlyChunkedCollection<Self> {
        precondition(count >= 0, "Can't divide into a negative number of chunks")
        guard let shares = Collection.Shares(base: self, count: Cardinal(UInt(count))) else {
            preconditionFailure("Can't divide a non-empty collection into 0 chunks")
        }
        return EvenlyChunkedCollection(inner: shares)
    }
}

extension Swift::Collection {
    @inlinable
    public func combinations<R: RangeExpression>(
        ofCount kRange: R
    ) -> CombinationsSequence<Self> where R.Bound == Int {
        CombinationsSequence(self, kRange: kRange)
    }

    @inlinable
    public func combinations(ofCount k: Int) -> CombinationsSequence<Self> {
        precondition(k >= 0, "Can't have combinations with a negative number of elements.")
        return CombinationsSequence(self, kRange: k...k)
    }
}

extension Swift::Collection {
    @inlinable
    public func compacted<Unwrapped>() -> CompactedCollection<Self, Unwrapped>
    where Element == Unwrapped? {
        CompactedCollection(base: self)
    }
}

extension Swift::Collection {
    @inlinable
    public func cycled() -> CycledSequence<Self> {
        CycledSequence(base: self)
    }

    @inlinable
    public func cycled(times: Int) -> CycledTimesCollection<Self> {
        CycledTimesCollection(base: self, times: times)
    }
}

extension Swift::Collection {
    @inlinable
    public func indexed() -> IndexedCollection<Self> {
        IndexedCollection(base: self)
    }
}

extension Swift::Collection {
    @inlinable
    public func min(
        count: Int,
        sortedBy areInIncreasingOrder: (Element, Element) throws -> Bool
    ) rethrows -> [Element] {
        guard count < self.count / 10 else {
            return Array(try sorted(by: areInIncreasingOrder).prefix(count))
        }
        return try min(count: Cardinal(UInt(count)), by: areInIncreasingOrder)
    }

    @inlinable
    public func max(
        count: Int,
        sortedBy areInIncreasingOrder: (Element, Element) throws -> Bool
    ) rethrows -> [Element] {
        guard count < self.count / 10 else {
            return Array(try sorted(by: areInIncreasingOrder).suffix(count))
        }
        return try max(count: Cardinal(UInt(count)), by: areInIncreasingOrder)
    }
}

extension Swift::Collection {
    @inlinable
    public func partitioningIndex(
        where belongsInSecondPartition: (Element) throws -> Bool
    ) rethrows -> Index {
        try index(partitioning: belongsInSecondPartition)
    }
}

extension Swift::Collection {
    @inlinable
    public func partitioned(
        by predicate: (Element) throws -> Bool
    ) rethrows -> (falseElements: [Element], trueElements: [Element]) {
        let parts = try partitioned(where: predicate)
        return (falseElements: parts.failing, trueElements: parts.satisfying)
    }
}

extension Swift::Collection {
    @inlinable
    public func permutations<R: RangeExpression>(
        ofCount kRange: R
    ) -> PermutationsSequence<Self> where R.Bound == Int {
        PermutationsSequence(inner: Collection.Permutations(base: self, lengths: Range(counts: kRange)))
    }

    @inlinable
    public func permutations(ofCount k: Int? = nil) -> PermutationsSequence<Self> {
        guard let k else { return PermutationsSequence(inner: Collection.Permutations(base: self)) }
        precondition(k >= 0, "Can't have permutations with a negative number of elements.")
        return permutations(ofCount: k...k)
    }
}

extension Swift::Collection {
    @inlinable
    public func randomStableSample<G: RandomNumberGenerator>(count k: Int, using rng: inout G) -> [Element] {
        guard k > 0 else { return [] }
        var remaining = count
        guard k < remaining else { return Array(self) }
        var result: [Element] = []
        result.reserveCapacity(k)
        var index = startIndex
        while result.count < k {
            if Int.random(in: 0..<remaining, using: &rng) < k - result.count {
                result.append(self[index])
            }
            formIndex(after: &index)
            remaining -= 1
        }
        return result
    }

    @inlinable
    public func randomStableSample(count k: Int) -> [Element] {
        var generator = SystemRandomNumberGenerator()
        return randomStableSample(count: k, using: &generator)
    }
}

extension Swift::Collection {
    @inlinable
    public func randomSample<G: RandomNumberGenerator>(count k: Int, using rng: inout G) -> [Element] {
        guard k > 0 else { return [] }
        var result: [Element] = []
        result.reserveCapacity(Swift.min(k, reservedSample))
        for element in prefix(k) { result.append(element) }
        var weight = 1.0
        var index = index(startIndex, offsetBy: k, limitedBy: endIndex) ?? endIndex
        while index != endIndex {
            weight *= nextW(k: k, using: &rng)
            let offset = nextOffset(w: weight, using: &rng)
            index = self.index(index, offsetBy: offset, limitedBy: endIndex) ?? endIndex
            guard index != endIndex else { break }
            result[Int.random(in: 0..<result.count, using: &rng)] = self[index]
            formIndex(after: &index)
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

extension Swift::Collection {
    @inlinable
    public func striding(by step: Int) -> StridingCollection<Self> {
        StridingCollection(base: self, stride: step)
    }
}

extension Swift::Collection {
    @inlinable
    public func endOfPrefix(while predicate: (Element) throws -> Bool) rethrows -> Index {
        try index(afterPrefix: predicate)
    }
}

extension Swift::Collection {
    @inlinable
    public func trimmingPrefix(while predicate: (Element) throws -> Bool) rethrows -> SubSequence {
        self[try index(afterPrefix: predicate)...]
    }
}

extension Swift::Collection {
    @inlinable
    public func windows(ofCount count: Int) -> WindowsOfCountCollection<Self> {
        WindowsOfCountCollection(base: self, windowSize: count)
    }
}
