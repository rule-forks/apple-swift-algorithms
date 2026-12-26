# swift-algorithms

Building this package gives a work under the AGPL 3.0 (`LICENSE`) or under rule.codes' commercial licence, sold at https://rule.codes.

A fork of `apple/swift-algorithms`. Not affiliated with `apple`.

The API of Apple's [swift-algorithms](https://github.com/apple/swift-algorithms) 1.2.1, over rule.codes' [collection](https://github.com/rule-codes/collection), [sequence](https://github.com/rule-codes/sequence), [standard-library-extensions](https://github.com/rule-codes/standard-library-extensions) and [exponential](https://github.com/rule-codes/exponential).

Code that is written against Apple's library builds against this one when its manifest changes the lines below. The module is still `Algorithms`, and Apple's own tests pass against it.

| Apple's name | What gives it here |
|---|---|
| `adjacentPairs()`, `windows(ofCount:)`, `chunks(ofCount:)`, `evenlyChunked(in:)`, the lazy `chunked(by:)` and `chunked(on:)`, `product(_:_:)`, `combinations(ofCount:)`, `permutations(ofCount:)`, `uniquePermutations(ofCount:)`, and `striding(by:)` and the lazy `split` of a collection | wrappers over the views of collection |
| `chain(_:_:)`, `cycled()`, `cycled(times:)`, `interspersed(with:)`, `joined(by:)`, the lazy `reductions` and `uniqued(on:)`, `uniqued()`, `firstNonNil(_:)`, and `striding(by:)` and the lazy `split` of a sequence | wrappers over the views of sequence, and one forwarder |
| `min(count:sortedBy:)`, `max(count:sortedBy:)`, `minAndMax(by:)`, `stablePartition(by:)`, `partitioned(by:)`, `partitioningIndex(where:)`, `rotate(toStartAt:)`, `reverse(subrange:)`, `endOfPrefix(while:)`, `startOfSuffix(while:)` and the trimming functions | forwarders to standard-library-extensions |
| `randomSample(count:using:)`, `randomStableSample(count:using:)` | Apple's algorithms, over the logarithms of exponential, so that a seeded generator draws the sample it draws with Apple's library |
| `partition(subrange:by:)` of a bidirectional collection | Apple's algorithm, so that the elements come in the order Apple's library gives |
| `compacted()`, `grouped(by:)` | the standard library |
| `indexed()`, `keyed(by:)`, and the functions that build an array at once: `chunked`, `joined(by:)` with a closure, `reductions`, `uniqued(on:)` | small loops and wrappers of this package, after Apple's |

```swift
// Apple's package
.package(url: "https://github.com/apple/swift-algorithms", from: "1.2.1")
.product(name: "Algorithms", package: "swift-algorithms")

// This fork
.package(url: "https://github.com/rule-forks/swift-algorithms", branch: "main")
.product(name: "Algorithms", package: "swift-algorithms")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, which is the same for this fork and for Apple's package, so the `package:` names stay and only the URL changes. Where another dependency still takes `https://github.com/apple/swift-algorithms`, the root package also sets a mirror, and SwiftPM fetches this fork in its place. SwiftPM reads the address with `.git` at its end as another one, so there is a line for each form:

```sh
swift package config set-mirror --original https://github.com/apple/swift-algorithms --mirror https://github.com/rule-forks/swift-algorithms
swift package config set-mirror --original https://github.com/apple/swift-algorithms.git --mirror https://github.com/rule-forks/swift-algorithms
```

A dependency that names a version of the upstream then takes this fork's `main` as well, because the root package names that branch. A scratch package on Linux with Swift 6.4.4 that also takes async-http-client 1.37.1 proved these lines on 25 December 2026: with both mirrors it builds and runs. Without them it builds with this fork as well, but SwiftPM warns that two addresses give one package name and that a later version will refuse this.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

`Guides` and `Sources/Algorithms/Documentation.docc` hold Apple's guides to the API and its documentation, unchanged. Apple's tests also reach names that are not public. `FlattenCollection`, `interspersedMap(_:with:)`, `nextPermutation()` and `_reverse(subrange:until:)` are here for those tests alone, and nothing else uses them. The fork's own tests are in `Fork Tests`.

No rule.codes package depends on this one.

`Tests/Same Input` gives this package and Apple's the same input from a seed and compares what comes out (`rule codes fork input`): the elements and their order are the same, and what is listed here differs.

## What differs from Apple's library

- input `how often a lazy view calls its closure`: the lazy `reductions`, `split`, `uniqued` and `joined(by:)` call the closure when an element is asked for, not one element ahead, and `joined(by:)` asks for a separator once
- input `how often the smallest by count are compared`: `min(count:)` and `max(count:)` sort what they keep in batches, so they compare more often on some inputs and less often on others
- input `how often minAndMax compares`: the last element of an odd number is not compared with itself
- input `a count no memory holds`: `min(count:)`, `max(count:)` and the random samples give every element where Apple's reserve memory for the count and stop the program or break their memory
- input `a step or a range near Int.max`: a stride or a range whose places overflow an `Int` in Apple's library gives its elements here
- input `an index moved outside a collection`: moving or reading past an end is a mistake of the caller in both, but the two do not stop the program at the same moves
- slower `Algorithms.adjacentPairs()`: 1.06 to 1.13 times the instructions; over an array or a range about six tenths of the extra is the runtime looking up the types of `collection`'s places under this package's index, over a string going backwards about half is grapheme walks from the start
- slower `Algorithms.windows(ofCount:)`: 1.08 to 1.09 times the instructions; about half of the extra is that lookup of types
- slower `Algorithms.chunks(ofCount:)`: 1.07 times the instructions on a string; about a quarter lookup of types, a quarter grapheme walks, the rest the range each place holds
- slower `Algorithms.cycled(times:)`: 1.07 to 1.09 times the instructions on a string; all of the extra is `sequence`'s repeated collection counting and measuring its base from the start at each move, which is to be repaired there
- slower `Algorithms.min(count:sortedBy:)`: up to 1.12 times the instructions, `max` and the plain forms too; `cardinal` keeps twice the count and sorts it in batches, about half of the extra where a comparison is given, a quarter otherwise
- slower `Algorithms.minAndMax()`: up to 1.17 times the instructions on a sequence read once; the comparing loop in `standard-library-extensions` costs less than Apple's, the extra is in the call around it
- slower `Algorithms.chunked(on:)`: 1.07 times the instructions when lazy; about two thirds of the extra is the runtime looking up the types of `collection`'s runs under this package's index
- slower `Algorithms.reductions(_:_:)`: 1.06 times the allocations where lazy, in the arrays built from it; why Apple's array grows less is not yet found

## License

This package's own code is under AGPL 3.0 only, in `LICENSE`. rule.codes sells a commercial licence for it at https://rule.codes. The names, the guides, the documentation, the tests and the code marked above as Apple's are Apple's and the Swift project authors', under the Apache 2.0 licence with its Runtime Library Exception in `LICENSE-APACHE`. Each file that comes from the original keeps its header, and a changed one says so.
