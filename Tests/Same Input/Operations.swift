import Algorithms

typealias Operation = (name: String, run: (Input) throws -> String)

/// What every sequence gives, the one that is read once too.
func sequenceOperations<S: Sequence>(
    _ kind: String, _ make: @escaping (Input) -> S, _ reading: @escaping (Input, S) -> Reading<S.Element>
) -> [Operation] where S.Element: Comparable & Hashable {
    func operation(_ name: String, _ run: @escaping (Input, S, Reading<S.Element>) throws -> String) -> Operation {
        ("\(kind) \(name)", { input in
            let s = make(input)
            return try run(input, s, reading(input, make(input)))
        })
    }
    return [
        operation("adjacentPairs") { _, s, r in
            let pairs = s.adjacentPairs()
            return "underestimated \(pairs.underestimatedCount) " + pairs.map { r.show($0.0) + r.show($0.1) }.joined(separator: " ")
        },
        operation("interspersed") { input, s, r in
            guard let separator = Array(make(input)).first else { return "no element to separate with" }
            let spread = s.interspersed(with: separator)
            return "underestimated \(spread.underestimatedCount) " + r.list(spread)
        },
        operation("striding") { input, s, r in
            let strided = s.striding(by: input.step)
            return "underestimated \(strided.underestimatedCount) " + r.list(strided) + " twice " + r.list(make(input).striding(by: input.step).striding(by: 2))
        },
        operation("uniqued") { _, s, r in r.list(s.uniqued()) },
        operation("uniqued on") { input, s, r in
            let meter = Meter(input.failAt)
            do { return try "\(r.list(s.uniqued(on: { try meter.attempt(); return r.key($0) % input.modulus }))) calls \(meter.calls)" }
            catch { return "threw after \(meter.calls)" }
        },
        operation("min max count") { input, s, r in
            let meter = Meter(input.failAt, written: input.sortCallsWritten)
            let order: (S.Element, S.Element) throws -> Bool = { try meter.attempt(); return r.key($0) / input.modulus < r.key($1) / input.modulus }
            do {
                var written = try "min \(r.list(s.min(count: input.first, sortedBy: order))) after \(meter.count)"
                written += try " max \(r.list(make(input).max(count: input.first, sortedBy: order))) after \(meter.count)"
                return written
            } catch { return "threw after \(meter.count)" }
        },
        operation("min max plain") { input, s, _ in "\(s.min(count: input.first)) \(make(input).max(count: input.first))" },
        operation("minAndMax") { input, s, r in
            let meter = Meter(input.failAt, written: input.extremeCallsWritten)
            var written = make(input).minAndMax().map { "\($0.min) \($0.max)" } ?? "none"
            do {
                let both = try s.minAndMax(by: { try meter.attempt(); return r.key($0) / input.modulus < r.key($1) / input.modulus })
                written += " by " + (both.map { r.show($0.min) + " " + r.show($0.max) } ?? "none")
            } catch { written += " threw" }
            return written + " calls \(meter.count)"
        },
        operation("partitioned") { input, s, r in
            let meter = Meter(input.failAt)
            do {
                let parts = try s.partitioned(by: { try meter.attempt(); return r.key($0) % input.modulus < input.threshold })
                return "\(r.list(parts.falseElements)) \(r.list(parts.trueElements)) calls \(meter.calls)"
            } catch { return "threw after \(meter.calls)" }
        },
        operation("grouped keyed") { input, s, r in
            let meter = Meter(input.failAt)
            var written = ""
            do {
                let groups = try s.grouped(by: { try meter.attempt(); return r.key($0) % input.modulus })
                written += groups.sorted { $0.key < $1.key }.map { "\($0.key):\(r.list($0.value))" }.joined()
                let keyed = try make(input).keyed(by: { try meter.attempt(); return r.key($0) % input.modulus })
                written += " keyed " + keyed.sorted { $0.key < $1.key }.map { "\($0.key):\(r.show($0.value))" }.joined()
                var conflicts = ""
                let resolved = try make(input).keyed(by: { r.key($0) % input.modulus }, resolvingConflictsWith: { key, old, new in
                    conflicts += " \(key):\(r.show(old))/\(r.show(new))"
                    return r.key(old) < r.key(new) ? old : new
                })
                written += " resolved " + resolved.sorted { $0.key < $1.key }.map { "\($0.key):\(r.show($0.value))" }.joined() + conflicts
            } catch { written += " threw" }
            return written + " calls \(meter.calls)"
        },
        operation("reductions") { input, s, r in
            let meter = Meter(input.failAt)
            var written = ""
            do {
                written += try "\(s.reductions(1, { try meter.attempt(); return $0 &* 31 &+ r.key($1) }))"
                written += try " into \(make(input).reductions(into: 1, { try meter.attempt(); $0 = $0 &* 31 &+ r.key($1) }))"
                written += try " own \(r.list(make(input).reductions({ try meter.attempt(); return r.key($0) < r.key($1) ? $1 : $0 })))"
            } catch { written += " threw" }
            return written + " calls \(meter.calls)"
        },
        operation("scan") { input, s, r in
            "\(s.scan(1, { $0 &* 7 &+ r.key($1) })) into \(make(input).scan(into: 1, { $0 = $0 &* 7 &+ r.key($1) })) own \(r.list(make(input).scan({ r.key($0) < r.key($1) ? $0 : $1 })))"
        },
        operation("firstNonNil") { input, s, r in
            let meter = Meter(input.failAt)
            do {
                let found: Int? = try s.firstNonNil { try meter.attempt(); return r.key($0) % input.modulus == input.threshold ? r.key($0) : nil }
                return "\(found.map(String.init) ?? "nil") calls \(meter.calls)"
            } catch { return "threw after \(meter.calls)" }
        },
        operation("compacted") { input, s, r in
            let optionals: [S.Element?] = s.map { r.key($0) % input.modulus < input.threshold ? nil : $0 }
            let one = OnePass(optionals).compacted()
            return "underestimated \(one.underestimatedCount) " + r.list(one) + " " + r.list(AnySequence(optionals).compacted())
        },
        operation("sample") { input, s, r in
            var generator = Seeded(state: input.seed)
            let sample = s.randomSample(count: max(0, input.first), using: &generator)
            let system = make(input).randomSample(count: max(0, input.first))
            return "\(r.list(sample)) draws \(generator.draws) next \(generator.next()) system \(system.count)"
        },
        operation("cycled product chain") { input, s, r in
            let others = Array(make(input).prefix(4))
            let product = Algorithms.product(s, others)
            let chained = chain(make(input), others)
            return "underestimated \(chained.underestimatedCount) " + product.prefix(200).map { r.show($0.0) + r.show($0.1) }.joined(separator: " ")
                + " chain " + r.list(chained)
        },
        operation("joined") { input, s, r in
            let pieces: [[S.Element]] = s.prefix(20).enumerated().map { place, element in Array(repeating: element, count: (place + input.modulus) % 3) }
            guard let filler = pieces.joined().first else { return "nothing to join" }
            let meter = Meter(input.failAt)
            var written = "value " + r.list(OnePass(pieces).joined(by: filler))
            written += " values " + r.list(OnePass(pieces).joined(by: [filler, filler]))
            do {
                written += try " closure " + r.list(OnePass(pieces).joined(by: { (_: [S.Element], _: [S.Element]) throws -> S.Element in try meter.attempt(); return filler }))
                written += try " closures " + r.list(OnePass(pieces).joined(by: { (a: [S.Element], b: [S.Element]) throws -> [S.Element] in try meter.attempt(); return a + b }))
            } catch { written += " threw" }
            let lazy = AnySequence(pieces).lazy.joined(by: { (_: [S.Element], _: [S.Element]) -> S.Element in meter.call(); return filler })
            written += " lazy " + lazily(lazy, meter, r.show)
            let longer = AnySequence(pieces).lazy.joined(by: { (a: [S.Element], _: [S.Element]) -> [S.Element] in meter.call(); return a })
            return written + " lazy sequence " + lazily(longer, meter, r.show)
        },
        operation("lazy") { input, s, r in
            let meter = Meter(written: input.lazyCallsWritten)
            var written = "reductions " + lazily(s.lazy.reductions(1, { meter.call(); return $0 &* 31 &+ r.key($1) }), meter, { "\($0)" })
            written += " into " + lazily(make(input).lazy.reductions(into: 1, { meter.call(); $0 = $0 &* 31 &+ r.key($1) }), meter, { "\($0)" })
            written += " own " + lazily(make(input).lazy.reductions({ meter.call(); return r.key($0) < r.key($1) ? $1 : $0 }), meter, r.show)
            written += " uniqued " + lazily(make(input).lazy.uniqued(on: { meter.call(); return r.key($0) % input.modulus }), meter, r.show)
            written += " split " + lazily(
                make(input).lazy.split(maxSplits: max(0, input.second), omittingEmptySubsequences: input.moves % 2 == 0, whereSeparator: {
                    meter.call(); return r.key($0) % input.modulus < input.threshold
                }), meter, { r.list($0) })
            if let separator = Array(make(input)).last {
                written += " split at " + lazily(
                    make(input).lazy.split(separator: separator, maxSplits: max(0, input.second), omittingEmptySubsequences: input.moves % 2 != 0), meter, { r.list($0) })
            }
            written += " scan \(Array(make(input).lazy.scan(1, { $0 &* 7 &+ r.key($1) })))"
            written += " scan into \(Array(make(input).lazy.scan(into: 1, { $0 = $0 &* 7 &+ r.key($1) })))"
            written += " scan own " + r.list(make(input).lazy.scan({ r.key($0) < r.key($1) ? $0 : $1 }))
            return written
        },
    ]
}

/// What a collection adds. Its own functions are called here, and their indices walked forward.
func collectionOperations<C: Collection>(
    _ kind: String, _ make: @escaping (Input) -> C, _ reading: @escaping (Input, C) -> Reading<C.Element>
) -> [Operation] where C.Element: Comparable & Hashable {
    func operation(_ name: String, _ run: @escaping (Input, C, Reading<C.Element>) throws -> String) -> Operation {
        ("\(kind) \(name)", { input in
            let c = make(input)
            return try run(input, c, reading(input, c))
        })
    }
    func views<V: Collection>(_ name: String, _ view: @escaping (Input, C) -> V, _ show: @escaping (V.Element, Reading<C.Element>) -> String) -> [Operation] {
        var both = [operation(name) { input, c, r in walk(view(input, c), input) { show($0, r) } }]
        // A move outside is asked of two bases: a view does not move otherwise over another.
        if kind == "array" || kind == "string" {
            both.append(operation("\(name) beyond") { input, c, _ in input.edge && input.outsideAsked ? beyond(view(input, c), input) : "" })
        }
        return both
    }
    var operations: [Operation] = []
    operations += views("adjacentPairs collection", { _, c in c.adjacentPairs() }, { $1.show($0.0) + $1.show($0.1) })
    operations += views("chunks", { input, c in c.chunks(ofCount: input.first) }, { $1.list($0) })
    operations += views("evenlyChunked", { input, c in c.evenlyChunked(in: input.first) }, { $1.list($0) })
    operations += views("windows", { input, c in c.windows(ofCount: input.first) }, { $1.list($0) })
    operations += views("indexed", { _, c in c.indexed() }, { $1.show($0.element) })
    operations += views("cycledTimes", { input, c in c.cycled(times: min(input.first, 4)) }, { $1.show($0) })
    operations += views("striding collection", { input, c in c.striding(by: input.step) }, { $1.show($0) })
    operations += views("striding twice", { input, c in c.striding(by: input.step).striding(by: max(1, input.second % 5)) }, { $1.show($0) })
    operations += views("product", { input, c in Algorithms.product(c, Array(c.prefix(input.modulus - 1))) }, { $1.show($0.0) + $1.show($0.1) })
    operations += views("chain", { input, c in chain(c, Array(c.prefix(input.modulus - 1))) }, { $1.show($0) })
    operations += views("compacted collection", { input, c in
        let r = reading(input, c)
        return Forward(base: c.map { r.key($0) % input.modulus < input.threshold ? nil : Optional($0) }).compacted()
    }, { $1.show($0) })
    operations += views("chunked lazy", { input, c in
        let r = reading(input, c)
        return c.lazy.chunked(by: { r.key($0) <= r.key($1) })
    }, { $1.list($0) })
    operations += views("chunked on lazy", { input, c in
        let r = reading(input, c)
        return c.lazy.chunked(on: { r.key($0) % input.modulus })
    }, { "\($0.0)" + $1.list($0.1) })
    operations += views("reductions lazy", { input, c in
        let r = reading(input, c)
        return c.lazy.reductions(1, { $0 &* 31 &+ r.key($1) })
    }, { element, _ in "\(element)" })
    operations += views("reductions own lazy", { input, c in
        let r = reading(input, c)
        return c.lazy.reductions({ r.key($0) < r.key($1) ? $1 : $0 })
    }, { $1.show($0) })
    operations += views("split lazy", { input, c in
        let r = reading(input, c)
        return c.lazy.split(maxSplits: max(0, input.second), omittingEmptySubsequences: input.moves % 2 == 0, whereSeparator: {
            r.key($0) % input.modulus < input.threshold
        })
    }, { $1.list($0) })
    operations += views("joined values", { input, c in
        let filler = Array(c.prefix(2))
        return pieces(c, input).joined(by: filler)
    }, { $1.show($0) })
    operations += views("joined closure lazy", { input, c in
        let filler = Array(c.prefix(2))
        return pieces(c, input).lazy.joined(by: { (_: [C.Element], _: [C.Element]) -> [C.Element] in filler })
    }, { $1.show($0) })
    operations += [
        operation("chunked counts") { input, c, r in
            let meter = Meter()
            var written = lazily(c.lazy.chunked(by: { meter.call(); return r.key($0) <= r.key($1) }), meter, { r.list($0) })
            written += " on " + lazily(c.lazy.chunked(on: { meter.call(); return r.key($0) % input.modulus }), meter, { "\($0.0)" + r.list($0.1) })
            return written
        },
        operation("chunked") { input, c, r in
            let meter = Meter(input.failAt)
            var written = ""
            do {
                written += try r.lists(c.chunked(by: { try meter.attempt(); return r.key($0) <= r.key($1) }))
                written += try " on " + c.chunked(on: { try meter.attempt(); return r.key($0) % input.modulus }).map { "\($0.0)" + r.list($0.1) }.joined()
            } catch { written += " threw" }
            return written + " calls \(meter.calls)"
        },
        operation("searches") { input, c, r in
            let meter = Meter(input.failAt)
            var written = ""
            func place(_ index: C.Index) -> Int { c.distance(from: c.startIndex, to: index) }
            do {
                written += try "endOfPrefix \(place(c.endOfPrefix(while: { try meter.attempt(); return r.key($0) % input.modulus < input.threshold })))"
                written += try " trimmingPrefix \(r.list(c.trimmingPrefix(while: { try meter.attempt(); return r.key($0) % input.modulus < input.threshold })))"
                // The places a binary search looks at are part of what it costs, and are written.
                let mark = input.second % (c.count + 1)
                let sorted = Forward(base: c.map(r.key).sorted())
                var looked: [Int] = []
                let found = try sorted.partitioningIndex(where: { try meter.attempt(); looked.append($0); return $0 >= mark })
                written += " partitioningIndex \(sorted.distance(from: sorted.startIndex, to: found)) looked \(looked)"
                written += try " over itself \(place(c.partitioningIndex(where: { try meter.attempt(); return r.key($0) % input.modulus >= input.threshold })))"
            } catch { written += " threw" }
            return written + " calls \(meter.calls)"
        },
        operation("joined collection") { input, c, r in
            guard let filler = c.first else { return "nothing to join" }
            let meter = Meter(written: input.lazyCallsWritten)
            var written = "value " + r.list(pieces(c, input).joined(by: filler))
            let lazy = pieces(c, input).lazy.joined(by: { (_: [C.Element], _: [C.Element]) -> C.Element in meter.call(); return filler })
            written += " lazy " + lazily(lazy, meter, r.show) + " count \(lazy.count) calls \(meter.count)"
            return written
        },
        operation("cycled") { input, c, r in
            r.list(c.cycled().prefix(input.moves % 2 == 0 ? 7 : 3 * c.count + 2))
        },
        operation("combinations") { input, c, r in
            let base = Array(c.prefix(8))
            let k = input.first
            let chosen = c.prefix(8).combinations(ofCount: k)
            var written = "count \(chosen.count) underestimated \(chosen.underestimatedCount) " + r.lists(chosen)
            let low = max(0, k % 6)
            written += " between " + r.lists(base.combinations(ofCount: low...(low + input.modulus)))
            written += " from \(base.combinations(ofCount: low...).count) " + r.lists(base.combinations(ofCount: ..<low))
            return written + " whole \(c.combinations(ofCount: min(max(0, k), 3)).count)"
        },
        operation("permutations") { input, c, r in
            let base = c.prefix(5)
            let k = input.first
            let chosen = base.permutations(ofCount: k)
            var written = "count \(chosen.count) underestimated \(chosen.underestimatedCount) " + r.lists(chosen)
            let low = max(0, k % 5)
            written += " all \(base.permutations().count) " + r.lists(base.permutations())
            written += " between \(base.permutations(ofCount: low...(low + input.modulus)).count) " + r.lists(base.permutations(ofCount: low..<(low + 2)))
            return written
        },
        operation("uniquePermutations") { input, c, r in
            let base = c.prefix(6)
            let k = input.first
            let low = max(0, k % 6)
            return r.lists(base.uniquePermutations(ofCount: k)) + " all " + r.lists(base.uniquePermutations())
                + " between " + r.lists(base.uniquePermutations(ofCount: low...(low + input.modulus)))
        },
        operation("min max of a collection") { input, c, r in
            let meter = Meter(written: input.sortCallsWritten)
            let order: (C.Element, C.Element) -> Bool = { meter.call(); return r.key($0) < r.key($1) }
            var written = "min \(r.list(c.min(count: input.first, sortedBy: order))) after \(meter.count)"
            written += " max \(r.list(c.max(count: input.first, sortedBy: order))) after \(meter.count)"
            return written + " plain \(c.min(count: input.first)) \(c.max(count: input.first))"
        },
        operation("stable sample") { input, c, r in
            var generator = Seeded(state: input.seed)
            let sample = c.randomStableSample(count: max(0, input.first), using: &generator)
            var written = "\(r.list(sample)) draws \(generator.draws) next \(generator.next())"
            written += " sample \(r.list(c.randomSample(count: max(0, input.first), using: &generator))) draws \(generator.draws)"
            return written + " system \(c.randomStableSample(count: max(0, input.first)).count) \(c.randomSample(count: max(0, input.first)).count)"
        },
    ]
    return operations
}

/// Arrays of the elements, some empty, for the joins.
func pieces<C: Collection>(_ c: C, _ input: Input) -> [[C.Element]] {
    var random = Random(seed: input.moves ^ 0xABCD)
    var rest = c[...]
    var pieces: [[C.Element]] = []
    for _ in 0..<random.number(0...8) {
        let piece = rest.prefix(random.number(0...3))
        pieces.append(Array(piece))
        rest = rest.dropFirst(piece.count)
    }
    return pieces
}

/// What goes backwards too: the views are walked back, and the trimming and suffix functions.
func bidirectionalOperations<C: BidirectionalCollection>(
    _ kind: String, _ make: @escaping (Input) -> C, _ reading: @escaping (Input, C) -> Reading<C.Element>
) -> [Operation] where C.Element: Comparable & Hashable {
    func operation(_ name: String, _ run: @escaping (Input, C, Reading<C.Element>) throws -> String) -> Operation {
        ("\(kind) \(name)", { input in
            let c = make(input)
            return try run(input, c, reading(input, c))
        })
    }
    func views<V: BidirectionalCollection>(_ name: String, _ view: @escaping (Input, C) -> V, _ show: @escaping (V.Element, Reading<C.Element>) -> String) -> Operation {
        operation(name) { input, c, r in walkBack(view(input, c), input) { show($0, r) } }
    }
    return [
        views("back adjacentPairs", { _, c in c.adjacentPairs() }, { $1.show($0.0) + $1.show($0.1) }),
        views("back evenlyChunked", { input, c in c.evenlyChunked(in: max(1, input.first)) }, { $1.list($0) }),
        views("back windows", { input, c in c.windows(ofCount: max(1, input.first)) }, { $1.list($0) }),
        views("back indexed", { _, c in c.indexed() }, { $1.show($0.element) }),
        views("back cycledTimes", { input, c in c.cycled(times: min(max(0, input.first), 4)) }, { $1.show($0) }),
        views("back product", { input, c in Algorithms.product(c, Array(c.prefix(input.modulus - 1))) }, { $1.show($0.0) + $1.show($0.1) }),
        views("back chain", { input, c in chain(c, Array(c.prefix(input.modulus - 1))) }, { $1.show($0) }),
        views("back compacted", { input, c in
            let r = reading(input, c)
            return c.map { r.key($0) % input.modulus < input.threshold ? nil : Optional($0) }.compacted()
        }, { $1.show($0) }),
        views("back chunked lazy", { input, c in
            let r = reading(input, c)
            return c.lazy.chunked(by: { r.key($0) <= r.key($1) })
        }, { $1.list($0) }),
        views("back chunked on lazy", { input, c in
            let r = reading(input, c)
            return c.lazy.chunked(on: { r.key($0) % input.modulus })
        }, { "\($0.0)" + $1.list($0.1) }),
        views("back joined", { input, c in pieces(c, input).joined(by: Array(c.prefix(2))) }, { $1.show($0) }),
        views("back joined closure", { input, c in
            let filler = Array(c.prefix(1))
            return pieces(c, input).lazy.joined(by: { (_: [C.Element], _: [C.Element]) -> [C.Element] in filler })
        }, { $1.show($0) }),
        operation("back interspersed") { input, c, r in
            let elements = Array(c)
            guard let separator = elements.first else { return "no element to separate with" }
            return walkBack(elements.interspersed(with: separator), input, r.show)
        },
        operation("suffixes") { input, c, r in
            let meter = Meter(input.failAt)
            var written = ""
            func place(_ index: C.Index) -> Int { c.distance(from: c.startIndex, to: index) }
            let belongs: (C.Element) throws -> Bool = { try meter.attempt(); return r.key($0) % input.modulus < input.threshold }
            do {
                written += try "startOfSuffix \(place(c.startOfSuffix(while: belongs))) @\(meter.calls)"
                written += try " suffix \(r.list(c.suffix(while: belongs))) @\(meter.calls)"
                written += try " trimming \(r.list(c.trimming(while: belongs))) @\(meter.calls)"
                written += try " trimmingSuffix \(r.list(c.trimmingSuffix(while: belongs)))"
                var slice = c[...]
                try slice.trimPrefix(while: belongs)
                written += " trimPrefix \(r.list(slice))"
                var both = c[...]
                try both.trim(while: belongs)
                written += " trim \(r.list(both))"
                var end = c[...]
                try end.trimSuffix(while: belongs)
                written += " trimSuffix \(r.list(end))"
            } catch { written += " threw" }
            return written + " calls \(meter.calls)"
        },
    ]
}

/// What changes a collection in place.
func mutableOperations<C: MutableCollection & BidirectionalCollection>(
    _ kind: String, _ make: @escaping (Input) -> C
) -> [Operation] where C.Element == Int {
    func operation(_ name: String, _ run: @escaping (Input, inout C) throws -> String) -> Operation {
        ("\(kind) \(name)", { input in
            var c = make(input)
            let written = try run(input, &c)
            return written + " left \(Array(c))"
        })
    }
    func place(_ c: C, _ offset: Int) -> C.Index { c.index(c.startIndex, offsetBy: offset) }
    func bounds(_ input: Input, _ c: C) -> (Range<C.Index>, Int, Int) {
        var random = Random(seed: input.moves)
        let low = random.number(0...c.count)
        let high = random.number(low...c.count)
        return (place(c, low)..<place(c, high), low, high)
    }
    func offset(_ c: C, _ index: C.Index) -> Int { c.distance(from: c.startIndex, to: index) }
    return [
        operation("stablePartition whole") { input, c in
            let meter = Meter(input.failAt)
            do {
                let boundary = try c.stablePartition(by: { try meter.attempt(); return $0 % input.modulus < input.threshold })
                return "\(offset(c, boundary)) calls \(meter.calls)"
            } catch { return "threw after \(meter.calls)" }
        },
        operation("stablePartition subrange") { input, c in
            let meter = Meter(input.failAt)
            let (range, _, _) = bounds(input, c)
            do {
                let boundary = try c.stablePartition(subrange: range, by: { try meter.attempt(); return $0 % input.modulus < input.threshold })
                return "\(offset(c, boundary)) calls \(meter.calls)"
            } catch { return "threw after \(meter.calls)" }
        },
        operation("forward only") { input, c in
            var random = Random(seed: input.moves)
            var forward = ForwardMutable(base: Array(c))
            let low = random.number(0...forward.base.count)
            let high = random.number(low...forward.base.count)
            let range = ForwardMutable.Index(offset: low)..<ForwardMutable.Index(offset: high)
            let meter = Meter(input.failAt)
            var written = ""
            do {
                let boundary = try forward.partition(subrange: range, by: { try meter.attempt(); return $0 % input.modulus < input.threshold })
                written += "partition \(boundary.offset) \(forward.base) @\(meter.calls)"
            } catch { written += "threw" }
            let moved = forward.rotate(subrange: range, toStartAt: .init(offset: random.number(low...high)))
            written += " rotate \(moved.offset) \(forward.base)"
            let whole = forward.rotate(toStartAt: .init(offset: random.number(0...forward.base.count)))
            return written + " whole \(whole.offset) \(forward.base)"
        },
        operation("rotate") { input, c in
            var random = Random(seed: input.moves ^ 7)
            let (range, low, high) = bounds(input, c)
            var written = "\(offset(c, c.rotate(subrange: range, toStartAt: place(c, random.number(low...high))))) \(Array(c))"
            written += " whole \(offset(c, c.rotate(toStartAt: place(c, random.number(0...c.count)))))"
            return written
        },
        operation("reverse partition") { input, c in
            let meter = Meter(input.failAt)
            let (range, _, _) = bounds(input, c)
            c.reverse(subrange: range)
            var written = "reversed \(Array(c))"
            do {
                let boundary = try c.partition(subrange: range, by: { try meter.attempt(); return $0 % input.modulus < input.threshold })
                written += " boundary \(offset(c, boundary))"
            } catch { written += " threw" }
            return written + " calls \(meter.calls)"
        },
        operation("out of order") { input, c in
            guard input.edge, c.count > 1 else { return "" }
            _ = c.rotate(subrange: place(c, 1)..<c.endIndex, toStartAt: c.startIndex)
            return "rotated to a place outside the subrange"
        },
    ]
}

/// A collection that changes in place and only goes forward.
struct ForwardMutable: MutableCollection {
    struct Index: Comparable {
        let offset: Int
        static func < (lhs: Index, rhs: Index) -> Bool { lhs.offset < rhs.offset }
    }

    var base: [Int]
    var startIndex: Index { Index(offset: 0) }
    var endIndex: Index { Index(offset: base.count) }
    func index(after i: Index) -> Index { Index(offset: i.offset + 1) }
    subscript(i: Index) -> Int {
        get { base[i.offset] }
        set { base[i.offset] = newValue }
    }
}

/// What removes elements in place.
func trimmingOperations<C: RangeReplaceableCollection & BidirectionalCollection>(
    _ kind: String, _ make: @escaping (Input) -> C, _ reading: @escaping (Input, C) -> Reading<C.Element>
) -> [Operation] {
    [("\(kind) trim in place", { input in
        let c = make(input)
        let r = reading(input, c)
        let meter = Meter(input.failAt)
        let belongs: (C.Element) throws -> Bool = { try meter.attempt(); return r.key($0) % input.modulus < input.threshold }
        var written = ""
        do {
            var both = c
            try both.trim(while: belongs)
            written += "trim \(r.list(both))"
            var start = c
            try start.trimPrefix(while: belongs)
            written += " trimPrefix \(r.list(start))"
            var end = c
            try end.trimSuffix(while: belongs)
            written += " trimSuffix \(r.list(end))"
        } catch { written += " threw" }
        return written + " calls \(meter.calls)"
    })]
}

func longRange(_ input: Input) -> Range<Int> { 0..<((input.longAsked ? Int.max : 1000) - input.modulus) }
func longPiece(_ input: Input) -> Int { max(1, (input.longAsked ? Int.max : 1000) / max(1, input.second % 7 + 1)) }

/// Very long ranges, where a count can overflow.
let longOperations: [Operation] = [
    ("long chunks", { input in
        let chunks = longRange(input).chunks(ofCount: longPiece(input))
        return "\(chunks.count) \(chunks.first.map { "\($0)" } ?? "-") \(chunks.last.map { "\($0)" } ?? "-")"
    }),
    ("long chunks walked", { input in "\(Array(longRange(input).chunks(ofCount: longPiece(input)).prefix(3)))" }),
    ("long shares", { input in
        let shares = longRange(input).evenlyChunked(in: max(1, min(input.first, 1000)))
        return "\(shares.count) \(Array(shares.prefix(3))) \(shares.last.map { "\($0)" } ?? "-")"
    }),
    ("long windows", { input in
        let windows = longRange(input).windows(ofCount: max(1, input.first))
        return "\(windows.count) \(windows.first.map { "\($0)" } ?? "-")"
    }),
    ("long pairs and places", { input in
        "\(longRange(input).adjacentPairs().count) \(longRange(input).indexed().count)"
    }),
    ("long striding", { input in
        let strided = longRange(input).striding(by: longPiece(input))
        return input.edge ? "\(Array(strided.prefix(9)))" : "\(strided.count) \(strided.last ?? -1)"
    }),
    ("long counts", { input in
        let base = 0..<(30 + input.ints.count % 40)
        guard input.edge else { return "\(base.prefix(30).combinations(ofCount: max(0, input.first)).count) \(base.prefix(12).permutations(ofCount: max(0, input.first)).count)" }
        return "\((0..<80).combinations(ofCount: 40).count) \(base.permutations().count)"
    }),
    ("long product", { input in
        let long = 0..<(Int.max / 2)
        if input.edge { return "\(Algorithms.product(long, long).count)" }
        return "\(Algorithms.product(long, 0..<2).count) \(Array(Algorithms.product(1..., "ab").prefix(input.modulus)).map { "\($0.0)\($0.1)" })"
    }),
    ("long cycled", { input in
        if input.edge { return "\((0..<(Int.max / 2)).cycled(times: 3).count)" }
        return "\((0..<(Int.max / 4)).cycled(times: 3).count) \(Array((0..<input.modulus).cycled(times: 2)))"
    }),
]

/// Views that go backwards only over a collection that reaches each place at once.
func randomAccessOperations<C: RandomAccessCollection>(
    _ kind: String, _ make: @escaping (Input) -> C, _ reading: @escaping (Input, C) -> Reading<C.Element>
) -> [Operation] where C.Element: Comparable & Hashable {
    [
        ("\(kind) back chunks", { input in
            let c = make(input)
            let r = reading(input, c)
            return walkBack(c.chunks(ofCount: max(1, input.first)), input) { r.list($0) }
        }),
        ("\(kind) back striding", { input in
            let c = make(input)
            let r = reading(input, c)
            return walkBack(c.striding(by: max(1, input.step)), input, r.show)
        }),
    ]
}
