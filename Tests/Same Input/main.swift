// The same input to this package and to swift-algorithms: `rule codes fork input --help` says how it runs.
import Foundation

// A precondition that stops the program is one of the answers compared; no backtrace is printed for it, which takes a second.
for stop in [SIGILL, SIGTRAP, SIGABRT, SIGSEGV, SIGBUS] { signal(stop, SIG_DFL) }

let ints = { (input: Input) in Reading<Int>(show: { String($0) }, key: { $0 }) }
let range: (Input, Range<Int>) -> Reading<Int> = { _, range in
    Reading(show: { String($0 &- range.lowerBound) }, key: { $0 &- range.lowerBound })
}
let characters = Reading<Character>(show: { String($0).debugDescription }, key: { $0.unicodeScalars.reduce(0) { $0 &+ Int($1.value) } })

/// A Set gives its elements in another order in each process: they are written as their place in that order.
func placed(_ set: Set<Int>) -> Reading<Int> {
    var places: [Int: Int] = [:]
    for (place, element) in set.enumerated() { places[element] = place }
    return Reading(show: { String(places[$0]!) }, key: { places[$0]! })
}

/// A set made once for each input, so that every look at it has one order.
final class Sets {
    var last: (ints: [Int], set: Set<Int>)?
    func set(_ input: Input) -> Set<Int> {
        if let last, last.ints == input.ints { return last.set }
        let set = Set(input.ints)
        last = (input.ints, set)
        return set
    }
}
let sets = Sets()

var operations: [Operation] = []
operations += sequenceOperations("array", { $0.ints }, { input, _ in ints(input) })
operations += collectionOperations("array", { $0.ints }, { input, _ in ints(input) })
operations += bidirectionalOperations("array", { $0.ints }, { input, _ in ints(input) })
operations += mutableOperations("array", { $0.ints })
operations += mutableOperations("slice", { ([7, 8] + $0.ints + [9])[2..<($0.ints.count + 2)] })
operations += trimmingOperations("array", { $0.ints }, { input, _ in ints(input) })
operations += sequenceOperations("range", { $0.range }, range)
operations += collectionOperations("range", { $0.range }, range)
operations += bidirectionalOperations("range", { $0.range }, range)
operations += sequenceOperations("string", { $0.text }, { _, _ in characters })
operations += collectionOperations("string", { $0.text }, { _, _ in characters })
operations += bidirectionalOperations("string", { $0.text }, { _, _ in characters })
operations += trimmingOperations("string", { $0.text }, { _, _ in characters })
operations += sequenceOperations("set", { sets.set($0) }, { _, set in placed(set) })
operations += collectionOperations("set", { sets.set($0) }, { _, set in placed(set) })
operations += collectionOperations("forward", { Forward(base: $0.ints) }, { input, _ in ints(input) })
operations += sequenceOperations("once", { OnePass($0.ints) }, { input, _ in ints(input) })
operations += randomAccessOperations("array", { $0.ints }, { input, _ in ints(input) })
operations += randomAccessOperations("range", { $0.range }, range)
operations += longOperations

Same(
    make: { random in Input(&random) },
    show: { input in input.shown },
    causes: [
        ("a count no memory holds", { input in
            var held = input
            if held.first == Input.beyondMemory { held.first = held.ints.count + 1 }
            return held
        }),
        ("a step or a range near Int.max", { input in
            var short = input
            if short.step == Int.max { short.step = short.ints.count + 1 }
            short.longAsked = false
            return short
        }),
        ("how often a lazy view calls its closure", { input in
            var quiet = input
            quiet.lazyCallsWritten = false
            return quiet
        }),
        ("how often the smallest by count are compared", { input in
            var quiet = input
            quiet.sortCallsWritten = false
            return quiet
        }),
        ("how often minAndMax compares", { input in
            var quiet = input
            quiet.extremeCallsWritten = false
            return quiet
        }),
        ("an index moved outside a collection", { input in
            var inside = input
            inside.outsideAsked = false
            return inside
        }),
    ],
    operations: operations
).run()
