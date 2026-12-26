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

internal import Exponential

@usableFromInline
internal let reservedSample = 1024

@usableFromInline
internal func nextW(k: Int, using rng: inout some RandomNumberGenerator) -> Double {
    Double.exp(Double.log(.random(in: 0..<1, using: &rng)) / Double(k))
}

@usableFromInline
internal func nextOffset(w: Double, using rng: inout some RandomNumberGenerator) -> Int {
    let offset = Double.log(.random(in: 0..<1, using: &rng)) / Double.log1p(-w)
    return offset < Double(Int.max) ? Int(offset) : Int.max
}
