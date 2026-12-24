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

internal enum InterspersedPart<Element> {
    case element(Element)
    case separator(Element, Element)
}

extension InterspersedPart {
    internal static func between(_ previous: CollectionOfOne<Self>, _ next: CollectionOfOne<Self>) -> Self {
        guard case .element(let previous) = previous[0], case .element(let next) = next[0] else {
            preconditionFailure("A separator stands between two elements")
        }
        return .separator(previous, next)
    }

    internal func map<Result>(
        _ transform: (Element) -> Result,
        with separator: (Element, Element) -> Result
    ) -> Result {
        switch self {
        case .element(let element): transform(element)
        case .separator(let previous, let next): separator(previous, next)
        }
    }
}
