import Algorithms
import Testing

@Suite
struct `Algorithms Tests` {
    struct Seeded: RandomNumberGenerator {
        var state: UInt64
    }
}

extension `Algorithms Tests`.Seeded {
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var word = state
        word = (word ^ (word >> 30)) &* 0xBF58_476D_1CE4_E5B9
        word = (word ^ (word >> 27)) &* 0x94D0_49BB_1331_11EB
        return word ^ (word >> 31)
    }
}

extension `Algorithms Tests` {
    @Test
    func `a seeded generator draws the samples it draws with the original`() {
        var generator = Seeded(state: 7)
        #expect((0..<1000).randomSample(count: 5, using: &generator) == [101, 325, 750, 336, 691])
        #expect((0..<1000).randomStableSample(count: 5, using: &generator) == [644, 656, 667, 702, 926])
        #expect(AnySequence(0..<1000).randomSample(count: 5, using: &generator) == [243, 303, 685, 439, 333])
    }

    @Test
    func `unique permutations come in the order of each value's first place`() {
        #expect(Array([2, 1, 2].uniquePermutations()) == [[2, 2, 1], [2, 1, 2], [1, 2, 2]])
    }

    @Test
    func `a trailing closure reaches the original's function`() {
        var numbers = [0, 1, 0, 2, 0]
        numbers.trim { $0 == 0 }
        #expect(numbers == [1, 0, 2])

        let (odd, even) = [1, 2, 3].partitioned { $0.isMultiple(of: 2) }
        #expect(odd == [1, 3])
        #expect(even == [2])
    }

    @Test
    func `partition of a bidirectional collection keeps the original's order`() {
        var numbers = [1, 2, 3, 4, 5, 6]
        let boundary = numbers.partition(subrange: 0..<6) { $0 < 4 }
        #expect(boundary == 3)
        #expect(numbers == [6, 5, 4, 3, 2, 1])
    }

    @Test(arguments: ["", "-", "a-b", "-a--b-"])
    func `pieces of a split are keys of their own`(text: String) {
        for limit in [0, 1, .max] {
            for omits in [true, false] {
                let pieces = text.lazy.split(separator: "-", maxSplits: limit, omittingEmptySubsequences: omits)
                #expect(Array(pieces) == text.split(separator: "-", maxSplits: limit, omittingEmptySubsequences: omits))
                #expect(Set(Array(pieces.indices) + [pieces.endIndex]).count == pieces.count + 1)
            }
        }
    }

    @Test
    func `a closure that throws gives its error and leaves every element`() {
        struct Refused: Swift.Error {}
        var numbers = [3, 1, 2]
        #expect(throws: Refused.self) {
            try numbers.stablePartition { number in
                guard number != 2 else { throw Refused() }
                return number > 1
            }
        }
        #expect(numbers.sorted() == [1, 2, 3])
    }

    @Test
    func `an endless cycle and an endless first factor are walked as far as asked`() {
        #expect(Array([1, 2].cycled().prefix(5)) == [1, 2, 1, 2, 1])
        #expect(product(1..., "ab").prefix(3).map { "\($0)\($1)" } == ["1a", "1b", "2a"])
    }
}
