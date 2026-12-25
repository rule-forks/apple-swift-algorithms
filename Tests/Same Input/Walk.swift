/// Moves indices forward and by a distance, and writes each place as its number from the start.
func walk<C: Collection>(_ c: C, _ input: Input, _ show: (C.Element) -> String) -> String {
    var random = Random(seed: input.moves)
    var places = [c.startIndex]
    while places.count <= 300, places[places.count - 1] != c.endIndex { places.append(c.index(after: places[places.count - 1])) }
    let complete = places[places.count - 1] == c.endIndex
    func place(_ index: C.Index) -> Int { places.firstIndex(of: index) ?? -1 }
    var written = "underestimated \(c.underestimatedCount) empty \(c.isEmpty)"
    written += " elements " + places.dropLast().map { show(c[$0]) }.joined(separator: ",")
    let hashable = places.compactMap { $0 as Any as? AnyHashable }
    written += " distinct \(Set(hashable).count) of \(hashable.count)"
    guard complete else { return written + " longer than 300" }
    let last = places.count - 1
    written += " count \(c.count) first \(c.first.map(show) ?? "-") end \(c.distance(from: c.startIndex, to: c.endIndex))"
    for _ in 0..<12 {
        let from = random.number(0...last)
        let to = random.number(from...last)
        let by = random.number(0...(last - from))
        let limit = random.number(0...last)
        // A limit behind the start stops nothing, so that move stays inside.
        let far = random.number(0...(limit >= from ? last + 2 : last - from))
        written += " |\(from),\(to): d \(c.distance(from: places[from], to: places[to]))"
        written += " by \(by) \(place(c.index(places[from], offsetBy: by)))"
        written += " far \(far) limit \(limit) \(c.index(places[from], offsetBy: far, limitedBy: places[limit]).map { String(place($0)) } ?? "nil")"
        written += " \(places[from] < places[to]) \(places[from] == places[to]) \(places[to] < places[from])"
        var moved = places[from]
        _ = c.formIndex(&moved, offsetBy: by, limitedBy: c.endIndex)
        written += " form \(place(moved))"
    }
    written += " drop \(c.dropFirst(2).prefix(3).map(show))"
    return written
}

/// The same backwards too.
func walkBack<C: BidirectionalCollection>(_ c: C, _ input: Input, _ show: (C.Element) -> String) -> String {
    var written = walk(c, input, show)
    var places = [c.startIndex]
    while places.count <= 300, places[places.count - 1] != c.endIndex { places.append(c.index(after: places[places.count - 1])) }
    guard places[places.count - 1] == c.endIndex else { return written }
    var random = Random(seed: input.moves ^ 0x5555)
    func place(_ index: C.Index) -> Int { places.firstIndex(of: index) ?? -1 }
    var back = [c.endIndex]
    while back.count <= 301, back[back.count - 1] != c.startIndex { back.append(c.index(before: back[back.count - 1])) }
    written += " back \(back.map(place)) last \(c.last.map(show) ?? "-") reversed \(c.reversed().prefix(20).map(show))"
    let last = places.count - 1
    for _ in 0..<12 {
        let from = random.number(0...last)
        let to = random.number(0...from)
        let limit = random.number(0...last)
        let far = random.number(0...(limit <= from ? last + 2 : from))
        written += " |\(from),\(to): d \(c.distance(from: places[from], to: places[to]))"
        written += " by \(place(c.index(places[from], offsetBy: to - from)))"
        written += " far \(far) limit \(limit) \(c.index(places[from], offsetBy: -far, limitedBy: places[limit]).map { String(place($0)) } ?? "nil")"
    }
    written += " suffix \(c.suffix(3).map(show))"
    return written
}

/// One move that leaves the collection, in an operation of its own: a precondition may stop the program.
func beyond<C: Collection>(_ c: C, _ input: Input) -> String {
    guard input.edge, input.outsideAsked else { return "" }
    let count = c.count
    switch input.moves % 3 {
    case 0: return "after the end \(c.distance(from: c.startIndex, to: c.index(after: c.endIndex)))"
    case 1: return "past the end \(c.distance(from: c.startIndex, to: c.index(c.startIndex, offsetBy: count + 1)))"
    default: _ = c[c.endIndex]; return "element at the end"
    }
}
