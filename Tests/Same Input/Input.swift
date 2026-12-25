struct Input {
    var ints: [Int]
    var text: String
    var lower: Int
    var edge: Bool
    var first: Int
    var second: Int
    var step: Int
    var modulus: Int
    var threshold: Int
    var failAt: Int
    var moves: UInt64
    var seed: UInt64
    // What a cause takes out of an input, each named in main.swift.
    var lazyCallsWritten: Bool
    var sortCallsWritten: Bool
    var extremeCallsWritten: Bool
    var longAsked: Bool
    var outsideAsked = true

    /// A count that no memory holds. Swift-algorithms reserves room for the count a sample or a minimum is asked for,
    /// and stops the program here. Nearer to Int.max the size of that room overflows and its memory is broken, so that
    /// what comes after it is not the same from run to run and cannot be compared.
    static let beyondMemory = 1 << 50

    init(_ random: inout Random) {
        let size = random.number(0...19)
        let length = size < 3 ? 0 : size < 12 ? random.number(1...5) : size < 19 ? random.number(6...20) : random.number(21...60)
        let spread = random.pick([1, 3, 8, 1000])
        ints = (0..<length).map { _ in random.number(-1...spread) }
        if random.chance(10) { ints.sort() }
        let letters: [Character] = ["a", "b", "c", " ", "-", ",", "é", "e\u{301}", "\r\n", "\u{1F469}\u{200D}\u{1F4BB}", "日", "A"]
        let few = random.number(1...letters.count)
        text = String((0..<length).map { _ in letters[random.number(0...(few - 1))] })
        lower = random.pick([0, 0, 1, -3, 1000, Int.max - 250, Int.min])
        // An edge input also asks what a precondition may refuse: a negative count, a place beyond the end.
        edge = random.chance(1)
        func count(_ random: inout Random) -> Int {
            if random.chance(2) { return Input.beyondMemory }
            if random.chance(1) { return 0 }
            return max(1, random.pick([1, 1, 1, 2, 2, 3, 3, 4, 5, length - 1, length, length + 1, random.number(0...(length + 2))]))
        }
        first = count(&random)
        second = count(&random)
        step = random.chance(2) ? Int.max : random.pick([1, 1, 2, 3, 4, 7, max(1, length), length + 1])
        if edge { if random.chance(50) { first = random.pick([-1, -2, 0]) } else { step = random.pick([-1, 0]) } }
        modulus = random.number(1...5)
        threshold = random.number(0...modulus)
        failAt = random.chance(15) ? random.number(1...max(1, length)) : 0
        moves = random.next()
        seed = random.next()
        // An input that differs is run again without each cause: what differs on nearly every input it asks is asked
        // of a few inputs in a hundred, which is still hundreds of them in a run.
        let counted = random.chance(4)
        lazyCallsWritten = counted
        sortCallsWritten = counted
        extremeCallsWritten = counted
        longAsked = random.chance(3)
    }

    var shown: String {
        "ints \(ints) text \(text.debugDescription) lower \(lower) edge \(edge) first \(first) second \(second) step \(step) "
            + "modulus \(modulus) threshold \(threshold) failAt \(failAt) moves \(moves) seed \(seed)"
    }

    var range: Range<Int> {
        let (end, overflow) = lower.addingReportingOverflow(ints.count)
        return lower..<(overflow ? Int.max : end)
    }
}
