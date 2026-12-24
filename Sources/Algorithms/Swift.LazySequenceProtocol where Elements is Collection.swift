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

extension Swift::LazySequenceProtocol where Elements: Swift::Collection {
    internal func interspersedMap<Result>(
        _ transform: @escaping (Element) -> Result,
        with separator: @escaping (Element, Element) -> Result
    ) -> InterspersedMapSequence<Elements, Result> {
        elements.lazy.map { CollectionOfOne(InterspersedPart.element($0)) }
            .joined(by: { InterspersedPart.between($0, $1) })
            .map { $0.map(transform, with: separator) }
    }
}
