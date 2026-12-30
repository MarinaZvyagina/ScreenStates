import Foundation
import Observation
import Testing
@testable import ScreenStates

@Suite("ScreenState")
struct ScreenStateTests {
    private struct SampleError: Error {}

    @Test("value is only non-nil for .data")
    func valueHelper() {
        #expect(ScreenState<Int>.data(42).value == 42)
        #expect(ScreenState<Int>.loading.value == nil)
    }

    @Test("error is only non-nil for .error")
    func errorHelper() {
        #expect(ScreenState<Int>.error(SampleError()).error != nil)
        #expect(ScreenState<Int>.empty.error == nil)
    }

    @Test("isLoading reflects state")
    func isLoadingHelper() {
        #expect(ScreenState<Int>.loading.isLoading)
        #expect(!ScreenState<Int>.empty.isLoading)
    }

    @Test("isEmpty reflects state")
    func isEmptyHelper() {
        #expect(ScreenState<Int>.empty.isEmpty)
        #expect(!ScreenState<Int>.loading.isEmpty)
    }

    @Test("isData reflects state")
    func isDataHelper() {
        #expect(ScreenState<Int>.data(42).isData)
        #expect(!ScreenState<Int>.loading.isData)
    }

    @Test("isError reflects state")
    func isErrorHelper() {
        #expect(ScreenState<Int>.error(SampleError()).isError)
        #expect(!ScreenState<Int>.empty.isError)
    }

    @Test("accessibilityAnnouncement is nil for .data")
    func accessibilityAnnouncementForData() {
        #expect(ScreenState<Int>.data(42).accessibilityAnnouncement == nil)
    }

    @Test("accessibilityAnnouncement matches the default Loading placeholder's text")
    func accessibilityAnnouncementForLoading() {
        #expect(ScreenState<Int>.loading.accessibilityAnnouncement == .screenStatesLoading)
    }

    @Test("accessibilityAnnouncement matches the default Empty placeholder's default title")
    func accessibilityAnnouncementForEmpty() {
        #expect(ScreenState<Int>.empty.accessibilityAnnouncement == .screenStatesNothingHere)
    }

    @Test("accessibilityAnnouncement combines the default Error placeholder's title and the error's description")
    func accessibilityAnnouncementForError() {
        let error = SampleError()
        #expect(ScreenState<Int>.error(error).accessibilityAnnouncement == "\(String.screenStatesSomethingWentWrong). \(error.localizedDescription)")
    }

    @Test("accessibilityAnnouncement uses the Connection Issue title instead for a connectivity URLError")
    func accessibilityAnnouncementForConnectivityError() {
        let error = URLError(.notConnectedToInternet)
        #expect(ScreenState<Int>.error(error).accessibilityAnnouncement == "\(String.screenStatesConnectionIssue). \(error.localizedDescription)")
    }

    @Test("accessibilityAnnouncement uses the Service Unavailable title instead for a 5xx ScreenStateServerError")
    func accessibilityAnnouncementForServerError() {
        let error = SampleServerError(statusCode: 503)
        #expect(ScreenState<Int>.error(error).accessibilityAnnouncement == "\(String.screenStatesServiceUnavailable). \(error.localizedDescription)")
    }

    @Test("isConnectivityError(_:) is true for a URLError indicating no connectivity or a timed-out request")
    func isConnectivityErrorForQualifyingCodes() {
        #expect(ScreenState<Int>.isConnectivityError(URLError(.notConnectedToInternet)))
        #expect(ScreenState<Int>.isConnectivityError(URLError(.networkConnectionLost)))
        #expect(ScreenState<Int>.isConnectivityError(URLError(.timedOut)))
    }

    @Test("isConnectivityError(_:) is false for every other error, including other URLError codes")
    func isConnectivityErrorForNonQualifyingErrors() {
        #expect(!ScreenState<Int>.isConnectivityError(URLError(.badURL)))
        #expect(!ScreenState<Int>.isConnectivityError(URLError(.cannotFindHost)))
        #expect(!ScreenState<Int>.isConnectivityError(SampleError()))
    }

    private struct SampleServerError: ScreenStateServerError {
        let statusCode: Int
    }

    @Test("isServerError(_:) is true for a ScreenStateServerError with a 5xx status code")
    func isServerErrorForQualifyingStatusCodes() {
        #expect(ScreenState<Int>.isServerError(SampleServerError(statusCode: 500)))
        #expect(ScreenState<Int>.isServerError(SampleServerError(statusCode: 503)))
        #expect(ScreenState<Int>.isServerError(SampleServerError(statusCode: 599)))
    }

    @Test("isServerError(_:) is false for a non-5xx status code or a non-conforming error")
    func isServerErrorForNonQualifyingErrors() {
        #expect(!ScreenState<Int>.isServerError(SampleServerError(statusCode: 404)))
        #expect(!ScreenState<Int>.isServerError(SampleServerError(statusCode: 200)))
        #expect(!ScreenState<Int>.isServerError(SampleServerError(statusCode: 499)))
        #expect(!ScreenState<Int>.isServerError(SampleServerError(statusCode: 600)))
        #expect(!ScreenState<Int>.isServerError(SampleError()))
        #expect(!ScreenState<Int>.isServerError(URLError(.notConnectedToInternet)))
    }

    private struct SampleDisplayableError: ScreenStateDisplayableError {
        let displayMessage: String
    }

    @Test("displayMessage(for:) returns displayMessage for a ScreenStateDisplayableError")
    func displayMessageForDisplayableError() {
        let error = SampleDisplayableError(displayMessage: "That article was removed.")
        #expect(ScreenState<Int>.displayMessage(for: error) == "That article was removed.")
    }

    @Test("displayMessage(for:) falls back to localizedDescription for every other error")
    func displayMessageForNonDisplayableError() {
        let error = SampleError()
        #expect(ScreenState<Int>.displayMessage(for: error) == error.localizedDescription)
    }

    @Test("accessibilityAnnouncement uses displayMessage(for:) instead of localizedDescription when the error is displayable")
    func accessibilityAnnouncementUsesDisplayMessage() {
        let error = SampleDisplayableError(displayMessage: "That article was removed.")
        #expect(ScreenState<Int>.error(error).accessibilityAnnouncement == "\(String.screenStatesSomethingWentWrong). That article was removed.")
    }

    @Test("Equatable compares by case and payload")
    func equatable() {
        #expect(ScreenState<Int>.data(1) == ScreenState<Int>.data(1))
        #expect(ScreenState<Int>.data(1) != ScreenState<Int>.data(2))
        #expect(ScreenState<Int>.empty == ScreenState<Int>.empty)
        #expect(ScreenState<Int>.loading != ScreenState<Int>.empty)
    }

    @Test("Hashable is usable as a Set/Dictionary key, consistent with Equatable")
    func hashable() {
        let states: Set<ScreenState<Int>> = [.data(1), .data(1), .data(2), .empty, .empty, .loading]
        #expect(states.count == 4)
        #expect(states.contains(.data(1)))
        #expect(states.contains(.data(2)))
        #expect(states.contains(.empty))
        #expect(states.contains(.loading))
    }

    @Test("Hashable treats two equal .error states (by the NSError bridge) as the same hash")
    func hashableErrorConsistentWithEquatable() {
        let lhs = ScreenState<Int>.error(SampleError())
        let rhs = ScreenState<Int>.error(SampleError())
        #expect(lhs == rhs)
        #expect(lhs.hashValue == rhs.hashValue)
    }

    @Test("debugDescription gives a concise one-line description for every case")
    func debugDescription() {
        #expect(ScreenState<Int>.empty.debugDescription == ".empty")
        #expect(ScreenState<Int>.loading.debugDescription == ".loading")
        #expect(ScreenState<Int>.data(42).debugDescription == ".data(42)")
        #expect(ScreenState<[Int]>.data([1, 2, 3]).debugDescription == ".data(3 items)")
        #expect(ScreenState<[Int]>.data([1]).debugDescription == ".data(1 item)")
        #expect(ScreenState<[Int]>.data([]).debugDescription == ".data(0 items)")
        let error = SampleError()
        #expect(ScreenState<Int>.error(error).debugDescription == ".error(\(error))")
    }

    @Test("map(_:) transforms the .data payload and leaves every other case untouched")
    func mapHelper() {
        #expect(ScreenState<Int>.data(2).map { $0 * 10 } == .data(20))
        #expect(ScreenState<Int>.empty.map { $0 * 10 } == .empty)
        #expect(ScreenState<Int>.loading.map { $0 * 10 } == .loading)
        let error = SampleError()
        #expect(ScreenState<Int>.error(error).map { $0 * 10 }.error is SampleError)
    }

    @Test("flatMap(_:) lets the transform produce a whole new ScreenState and leaves every other case untouched")
    func flatMapHelper() {
        #expect(ScreenState<[Int]>.data([1, 2]).flatMap { $0.isEmpty ? .empty : .data($0.count) } == .data(2))
        #expect(ScreenState<[Int]>.data([]).flatMap { $0.isEmpty ? .empty : .data($0.count) } == .empty)
        #expect(ScreenState<[Int]>.empty.flatMap { .data($0.count) } == .empty)
        #expect(ScreenState<[Int]>.loading.flatMap { .data($0.count) } == .loading)
        let error = SampleError()
        #expect(ScreenState<[Int]>.error(error).flatMap { .data($0.count) }.error is SampleError)
    }

    private static let representativeStates: [ScreenState<Int>] = [.data(2), .empty, .loading, .error(SampleError())]

    @Test(
        "map(_:) obeys the functor identity law: mapping with the identity function changes nothing",
        arguments: representativeStates
    )
    func mapIdentityLaw(state: ScreenState<Int>) {
        #expect(state.map { $0 } == state)
    }

    @Test(
        "map(_:) obeys the functor composition law: mapping with f then g equals mapping with g after f, in one step",
        arguments: representativeStates
    )
    func mapCompositionLaw(state: ScreenState<Int>) {
        let f = { (value: Int) in value * 2 }
        let g = { (value: Int) in value + 1 }
        #expect(state.map(f).map(g) == state.map { g(f($0)) })
    }

    @Test(
        "flatMap(_:) obeys the monad right-identity law: flatMapping into .data($0) changes nothing",
        arguments: representativeStates
    )
    func flatMapRightIdentityLaw(state: ScreenState<Int>) {
        #expect(state.flatMap { .data($0) } == state)
    }

    @Test("flatMap(_:) obeys the monad left-identity law: .data(value).flatMap(f) equals f(value)")
    func flatMapLeftIdentityLaw() {
        let f = { (value: Int) in ScreenState<Int>.data(value * 2) }
        #expect(ScreenState.data(5).flatMap(f) == f(5))
    }

    @Test(
        "flatMap(_:) obeys the monad associativity law: flatMapping with f then g equals flatMapping with a combined transform, in one step",
        arguments: representativeStates
    )
    func flatMapAssociativityLaw(state: ScreenState<Int>) {
        let f = { (value: Int) in ScreenState<Int>.data(value * 2) }
        let g = { (value: Int) in value.isMultiple(of: 4) ? ScreenState<Int>.data(value + 1) : .empty }
        #expect(state.flatMap(f).flatMap(g) == state.flatMap { f($0).flatMap(g) })
    }

    /// A collection standing in for a large real payload, counting every
    /// element access -- used below to lock in, deterministically rather
    /// than via a flaky wall-clock measurement, that `map(_:)`/`flatMap(_:)`
    /// call `transform` exactly once. (They can't iterate the collection
    /// themselves regardless -- neither has a `Value: Collection`
    /// constraint to index into it with -- so `accessCount` only guards
    /// against a future change that added one and then did.)
    private struct AccessCountingCollection: RandomAccessCollection {
        // A reference-type counter, so the subscript can stay a plain
        // (non-mutating) `get` -- matching how `Collection`'s own
        // subscript requirement is declared -- while still recording
        // accesses across copies of this value type.
        private final class Counter { var accessCount = 0 }
        private let counter = Counter()
        let elementCount: Int

        var accessCount: Int { counter.accessCount }

        var startIndex: Int { 0 }
        var endIndex: Int { elementCount }

        subscript(position: Int) -> Int {
            counter.accessCount += 1
            return position
        }
    }

    @Test("map(_:) calls transform exactly once and never iterates a large wrapped collection itself")
    func mapNeverIteratesTheCollectionItself() {
        var transformCallCount = 0

        let result = ScreenState.data(AccessCountingCollection(elementCount: 1_000_000)).map { value in
            transformCallCount += 1
            // Captures `value.accessCount` before the transform touches
            // anything else -- still 0 only if `map(_:)` itself never
            // indexed into the collection on the way here.
            return value.accessCount
        }

        #expect(transformCallCount == 1)
        #expect(result == .data(0))
    }

    @Test("flatMap(_:) calls transform exactly once and never iterates a large wrapped collection itself")
    func flatMapNeverIteratesTheCollectionItself() {
        var transformCallCount = 0

        let result = ScreenState.data(AccessCountingCollection(elementCount: 1_000_000)).flatMap { value in
            transformCallCount += 1
            return .data(value.accessCount)
        }

        #expect(transformCallCount == 1)
        #expect(result == .data(0))
    }
}

@Suite("ScreenStateStore")
@MainActor
struct ScreenStateStoreTests {
    private struct SampleError: Error {}

    // A compile-time check, not a runtime one: `assertSendable(_:)`'s
    // `T: Sendable` constraint means this file fails to *build* (not just
    // fails this test) if any of these three ever stopped conforming --
    // the strongest guarantee available for a conformance with no
    // runtime-observable behavior of its own.
    //
    // Audited 2026-11-07, empirically (removing each `Sendable` in turn
    // and re-running this test) rather than just by reasoning: every
    // public type already satisfied `Sendable` *without* an explicit
    // declaration -- `ScreenStateStore`/`ScreenAnalyticsService` because
    // a type entirely isolated to one global actor (`@MainActor` here)
    // is implicitly safe to share regardless of its stored properties'
    // own Sendability, and even SwiftUI `View`-conforming structs with
    // plain (non-`@Sendable`) closures passed the same way, since `View`
    // conformance infers the same whole-type `@MainActor` isolation (see
    // `ScreenStateView`'s `Equatable` conformance for where that exact
    // inference was confirmed before). So nothing here was actually
    // *missing* -- these three explicit annotations document an
    // already-true guarantee and double as a regression guard: an
    // implicit conformance would silently stop applying if a future
    // change broke it, while an explicit one fails to compile instead.
    // UIKit/SwiftUI view types were left without an explicit annotation,
    // matching how neither `UIView` nor `View` conformers are `Sendable`
    // in Apple's own frameworks either.
    @Test("ScreenStateStore, ScreenAnalyticsService, and ScreenStatePreviewError are Sendable")
    func sendableConformance() {
        func assertSendable<T: Sendable>(_ value: T) {}
        assertSendable(ScreenStateStore<Int>())
        assertSendable(ScreenAnalyticsService(trackers: []))
        assertSendable(ScreenStatePreviewError())
    }

    @Test("load(_:) success maps to .data")
    func loadSuccess() async {
        let store = ScreenStateStore<Int>()
        await store.load { 7 }
        #expect(store.state == .data(7))
    }

    @Test("load(_:) failure maps to .error")
    func loadFailure() async {
        let store = ScreenStateStore<Int>()
        await store.load { throw SampleError() }
        #expect(store.state.error is SampleError)
    }

    @Test("load(_:) drops a stale result once a newer call has already started")
    func loadDropsStaleResult() async {
        let store = ScreenStateStore<Int>()
        let gate = Gate()

        let staleTask = Task {
            await store.load {
                await gate.waitForOpen()
                return 1
            }
        }
        await gate.waitForStart()

        await store.load { 2 }
        #expect(store.state == .data(2))

        await gate.open()
        await staleTask.value

        #expect(store.state == .data(2))
    }

    @Test("cancel() leaves state untouched by a load(_:) that was in flight")
    func cancelLeavesStateDuringLoad() async {
        let store = ScreenStateStore<Int>()
        let gate = Gate()

        let task = Task {
            await store.load {
                await gate.waitForOpen()
                return 7
            }
        }
        await gate.waitForStart()
        #expect(store.state.isLoading)

        store.cancel()
        await gate.open()  // let `operation` resolve anyway, as if unaware of the cancellation
        await task.value

        #expect(store.state.isLoading)
    }

    @Test("cancel() is a no-op when nothing is in flight")
    func cancelWithNothingInFlight() async {
        let store = ScreenStateStore<Int>()
        store.setData(1)
        store.cancel()
        #expect(store.state == .data(1))
    }

    @Test("cancel() called twice in a row mid-flight behaves the same as calling it once")
    func cancelTwiceInARowMidFlight() async {
        let store = ScreenStateStore<Int>()
        let gate = Gate()

        let task = Task {
            await store.load {
                await gate.waitForOpen()
                return 7
            }
        }
        await gate.waitForStart()

        store.cancel()
        store.cancel()  // Task.cancel() is itself idempotent; this should have no additional effect.
        await gate.open()
        await task.value

        #expect(store.state.isLoading)
    }

    @Test("cancel() is a no-op when the most recent operation already finished")
    func cancelAfterOperationAlreadyFinished() async {
        let store = ScreenStateStore<Int>()
        await store.load { 7 }
        #expect(store.state == .data(7))

        // currentTask is non-nil here, but already complete -- unlike
        // cancelWithNothingInFlight above, where it's nil outright.
        store.cancel()
        #expect(store.state == .data(7))
    }

    @Test("deinit doesn't crash when no operation was ever started")
    func deinitWithNoCurrentTask() {
        _ = ScreenStateStore<Int>()
    }

    @Test("deinit doesn't crash cancelling an already-finished task")
    func deinitWithFinishedCurrentTask() async {
        func makeLoadAndDrop() async {
            let store = ScreenStateStore<Int>()
            await store.load { 7 }
            // `store` goes out of scope here, right after `load(_:)` already
            // finished -- deinit's `currentTask?.cancel()` runs against a
            // task that's already complete.
        }
        await makeLoadAndDrop()
    }

    // Audit finding for `currentTask`'s Task lifecycle: `self` holds
    // `currentTask` strongly, and that Task's own closure captures
    // `[weak self]` (see `load(_:)` and its siblings in ScreenState.swift)
    // -- confirmed, by temporarily capturing `self` strongly there instead
    // and re-running this test, that it makes no observable difference
    // *after* an operation has finished: a completed Task releases its
    // closure's captures on return regardless of capture style, so there's
    // no leftover retention either way once `load(_:)` has already
    // returned. `[weak self]` still matters for a *still-running*
    // operation -- without it, the store couldn't become eligible for
    // deallocation until that operation finishes, even once every other
    // reference to it is already gone -- but that case isn't
    // independently testable through the public async API: observing it
    // would require a caller suspended inside `load(_:)` to have already
    // dropped its own reference to the store, which is a contradiction,
    // since that caller's own local binding is itself a live strong
    // reference for the whole suspension.
    @Test("the store has no leftover retention after an operation finishes and its last reference is dropped")
    func noLeftoverRetentionAfterOperationFinishes() async {
        weak var weakStore: ScreenStateStore<Int>?

        func makeLoadAndDrop() async {
            let store = ScreenStateStore<Int>()
            weakStore = store
            await store.load { 7 }
        }
        await makeLoadAndDrop()

        #expect(weakStore == nil)
    }

    @Test("loadCollection(_:) maps an empty result to .empty")
    func loadCollectionEmpty() async {
        let store = ScreenStateStore<[Int]>()
        await store.loadCollection { [] }
        #expect(store.state.isEmpty)
    }

    @Test("loadCollection(_:) maps a non-empty result to .data")
    func loadCollectionNonEmpty() async {
        let store = ScreenStateStore<[Int]>()
        await store.loadCollection { [1, 2, 3] }
        #expect(store.state == .data([1, 2, 3]))
    }

    @Test("loadCollection(_:) drops a stale result once a newer call has already started")
    func loadCollectionDropsStaleResult() async {
        let store = ScreenStateStore<[Int]>()
        let gate = Gate()

        let staleTask = Task {
            await store.loadCollection {
                await gate.waitForOpen()
                return [1]
            }
        }
        await gate.waitForStart()

        await store.loadCollection { [2, 3] }
        #expect(store.state == .data([2, 3]))

        await gate.open()
        await staleTask.value

        #expect(store.state == .data([2, 3]))
    }

    @Test("loadNextPage(_:) appends the new page to the existing .data collection")
    func loadNextPageAppendsToExistingData() async {
        let store = ScreenStateStore<[Int]>()
        store.setData([1, 2])
        await store.loadNextPage { [3, 4] }
        #expect(store.state == .data([1, 2, 3, 4]))
    }

    @Test("loadNextPage(_:) appends in place instead of copying the entire existing collection")
    func loadNextPageAppendsInPlaceWithoutCopyingExistingData() async {
        // A deterministic stand-in for a wall-clock benchmark: with ample
        // reserved capacity already in place, an in-place append keeps the
        // same underlying buffer, while a copy-on-write-forced copy (the
        // regression this guards against -- `var combined = existing;
        // combined.append(...)` while `self` still holds its own
        // reference to `existing` for the whole duration) would allocate a
        // new one every single call, which is effectively O(n^2) across
        // many pages of a growing collection. `bufferAddress(of:)` is a
        // dedicated top-level function rather than inlined here so its
        // `.data` binding is released on return, instead of lingering
        // alive across the `await` below the way a local `guard case`
        // binding in this test function would under a debug build.
        let store = storeWithLargeSeedCollection()

        let bufferBefore = bufferAddress(of: store)
        await store.loadNextPage { [1, 2, 3] }
        let bufferAfter = bufferAddress(of: store)

        #expect(bufferBefore == bufferAfter)
        #expect(store.state == .data(Array(0..<10_000) + [1, 2, 3]))
    }

    @Test("loadNextPage(_:) sets isLoadingNextPage while in flight, then clears it")
    func loadNextPageSetsIsLoadingNextPageWhileInFlight() async {
        let store = ScreenStateStore<[Int]>()
        store.setData([1])
        let gate = Gate()

        let task = Task {
            await store.loadNextPage {
                await gate.waitForOpen()
                return [2]
            }
        }
        await gate.waitForStart()
        #expect(store.isLoadingNextPage)

        await gate.open()
        await task.value

        #expect(!store.isLoadingNextPage)
        #expect(store.state == .data([1, 2]))
    }

    @Test("loadNextPage(_:) does nothing when state isn't .data")
    func loadNextPageDoesNothingWithoutExistingData() async {
        let store = ScreenStateStore<[Int]>()
        let counter = AttemptCounter()
        await store.loadNextPage {
            _ = await counter.next()
            return [1]
        }
        #expect(await counter.count == 0)
        #expect(store.state.isLoading)
        #expect(!store.isLoadingNextPage)
    }

    @Test("loadNextPage(_:) failure leaves old pages in place and reports loadNextPageError")
    func loadNextPageFailureLeavesPagesInPlace() async {
        let store = ScreenStateStore<[Int]>()
        store.setData([1, 2])
        await store.loadNextPage { throw SampleError() }
        #expect(store.state == .data([1, 2]))
        #expect(store.loadNextPageError is SampleError)
    }

    @Test("loadNextPage(_:) success clears a stale loadNextPageError from a previous failed page fetch")
    func loadNextPageSuccessClearsStaleError() async {
        let store = ScreenStateStore<[Int]>()
        store.setData([1])
        await store.loadNextPage { throw SampleError() }
        #expect(store.loadNextPageError is SampleError)

        await store.loadNextPage { [2] }
        #expect(store.loadNextPageError == nil)
        #expect(store.state == .data([1, 2]))
    }

    @Test("loadNextPage(_:) drops a stale result once a newer call has already started")
    func loadNextPageDropsStaleResult() async {
        let store = ScreenStateStore<[Int]>()
        store.setData([1])
        let gate = Gate()

        let staleTask = Task {
            await store.loadNextPage {
                await gate.waitForOpen()
                return [2]
            }
        }
        await gate.waitForStart()

        await store.loadNextPage { [3] }
        #expect(store.state == .data([1, 3]))

        await gate.open()
        await staleTask.value

        #expect(store.state == .data([1, 3]))
    }

    @Test("loadWithRetry(_:) succeeds on the first attempt without invoking backoff")
    func loadWithRetrySucceedsFirstTry() async {
        let store = ScreenStateStore<Int>()
        var backoffCalls = 0
        await store.loadWithRetry(backoff: { _ in
            backoffCalls += 1
            return .zero
        }) { 7 }
        #expect(store.state == .data(7))
        #expect(backoffCalls == 0)
    }

    @Test("loadWithRetry(_:) retries after a failure and succeeds")
    func loadWithRetrySucceedsAfterRetry() async {
        let store = ScreenStateStore<Int>()
        let counter = AttemptCounter()
        await store.loadWithRetry(backoff: { _ in .zero }) {
            if await counter.next() == 1 { throw SampleError() }
            return 42
        }
        #expect(store.state == .data(42))
    }

    @Test("loadWithRetry(_:) settles into .error once maxAttempts is exhausted")
    func loadWithRetryExhaustsAttempts() async {
        let store = ScreenStateStore<Int>()
        let counter = AttemptCounter()
        await store.loadWithRetry(maxAttempts: 3, backoff: { _ in .zero }) {
            _ = await counter.next()
            throw SampleError()
        }
        #expect(store.state.error is SampleError)
        #expect(await counter.count == 3)
    }

    @Test("loadWithRetry(_:) keeps state .loading across retries")
    func loadWithRetryStaysLoadingAcrossRetries() async {
        let store = ScreenStateStore<Int>()
        let gate = Gate()
        let counter = AttemptCounter()

        let task = Task {
            await store.loadWithRetry(backoff: { _ in .zero }) {
                if await counter.next() == 1 { throw SampleError() }
                await gate.waitForOpen()
                return 42
            }
        }

        await gate.waitForStart()
        #expect(store.state.isLoading)

        await gate.open()
        await task.value

        #expect(store.state == .data(42))
    }

    @Test("loadWithRetry(_:) calls backoff with the attempt number that just failed")
    func loadWithRetryPassesAttemptNumberToBackoff() async {
        let store = ScreenStateStore<Int>()
        var backoffAttempts: [Int] = []
        let counter = AttemptCounter()

        await store.loadWithRetry(
            maxAttempts: 3,
            backoff: { attempt in
                backoffAttempts.append(attempt)
                return .zero
            }
        ) {
            if await counter.next() < 3 { throw SampleError() }
            return 1
        }

        #expect(backoffAttempts == [1, 2])
        #expect(store.state == .data(1))
    }

    @Test("loadWithRetry(_:) drops a stale result once a newer call has already started")
    func loadWithRetryDropsStaleResult() async {
        let store = ScreenStateStore<Int>()
        let gate = Gate()

        let staleTask = Task {
            await store.loadWithRetry(backoff: { _ in .zero }) {
                await gate.waitForOpen()
                return 1
            }
        }
        await gate.waitForStart()

        await store.load { 2 }
        #expect(store.state == .data(2))

        await gate.open()
        await staleTask.value

        #expect(store.state == .data(2))
    }

    @Test("cancel() leaves state untouched by a loadWithRetry(_:) that was in flight")
    func cancelLeavesStateDuringRetry() async {
        let store = ScreenStateStore<Int>()
        let gate = Gate()

        let task = Task {
            await store.loadWithRetry(backoff: { _ in .zero }) {
                await gate.waitForOpen()
                return 7
            }
        }
        await gate.waitForStart()
        #expect(store.state.isLoading)

        store.cancel()
        await gate.open()
        await task.value

        #expect(store.state.isLoading)
    }

    @Test("manual setters update state directly")
    func manualSetters() {
        let store = ScreenStateStore<Int>()

        store.setEmpty()
        #expect(store.state.isEmpty)

        store.setData(9)
        #expect(store.state.value == 9)

        store.setError(SampleError())
        #expect(store.state.error is SampleError)

        store.setLoading()
        #expect(store.state.isLoading)
    }

    @Test("setData(_:) with an unchanged Equatable payload doesn't trigger a redundant @Observable invalidation")
    func setDataSkipsRedundantInvalidation() {
        let store = ScreenStateStore<Int>()
        store.setData(1)

        // `onChange` is `@Sendable`; this test drives it synchronously on
        // the same task that reads `didChange` below, so there's no real
        // concurrent access for `nonisolated(unsafe)` to paper over.
        nonisolated(unsafe) var didChange = false
        withObservationTracking {
            _ = store.state
        } onChange: {
            didChange = true
        }

        store.setData(1)
        #expect(!didChange)
        #expect(store.state.value == 1)
    }

    @Test("setData(_:) with a changed Equatable payload still invalidates")
    func setDataInvalidatesOnRealChange() {
        let store = ScreenStateStore<Int>()
        store.setData(1)

        // `onChange` is `@Sendable`; this test drives it synchronously on
        // the same task that reads `didChange` below, so there's no real
        // concurrent access for `nonisolated(unsafe)` to paper over.
        nonisolated(unsafe) var didChange = false
        withObservationTracking {
            _ = store.state
        } onChange: {
            didChange = true
        }

        store.setData(2)
        #expect(didChange)
        #expect(store.state.value == 2)
    }

    /// A reference type with property-based `==`, not Swift's default
    /// identity-based one -- used to confirm `setData(_:)`'s redundant-
    /// invalidation guard follows `Value`'s own `==`, not `===`, since
    /// `ScreenStateStore` makes no assumption about `Value` being a value
    /// type.
    private final class SampleArticle: Equatable {
        let title: String
        init(title: String) { self.title = title }
        static func == (lhs: SampleArticle, rhs: SampleArticle) -> Bool { lhs.title == rhs.title }
    }

    @Test("setData(_:) skips a redundant invalidation for a reference-type Value whose == is property-based, not identity-based")
    func setDataSkipsRedundantInvalidationForReferenceTypeValue() {
        let store = ScreenStateStore<SampleArticle>()
        store.setData(SampleArticle(title: "Breaking News"))

        nonisolated(unsafe) var didChange = false
        withObservationTracking {
            _ = store.state
        } onChange: {
            didChange = true
        }

        // A different instance, but == by title -- the guard should treat
        // this the same as passing the exact same instance back.
        store.setData(SampleArticle(title: "Breaking News"))
        #expect(!didChange)
    }

    @Test("setData(_:) still invalidates for a reference-type Value whose == reports a real change")
    func setDataInvalidatesOnRealChangeForReferenceTypeValue() {
        let store = ScreenStateStore<SampleArticle>()
        store.setData(SampleArticle(title: "Breaking News"))

        nonisolated(unsafe) var didChange = false
        withObservationTracking {
            _ = store.state
        } onChange: {
            didChange = true
        }

        store.setData(SampleArticle(title: "Updated Headline"))
        #expect(didChange)
        #expect(store.state.value?.title == "Updated Headline")
    }

    @Test("reset(to:) defaults to .loading")
    func resetDefaultsToLoading() {
        let store = ScreenStateStore<Int>()
        store.setData(1)
        store.reset()
        #expect(store.state.isLoading)
    }

    @Test("reset(to:) snaps the store to the given state")
    func resetToGivenState() {
        let store = ScreenStateStore<Int>()
        store.setData(1)
        store.reset(to: .empty)
        #expect(store.state.isEmpty)
    }

    @Test("reset(to:) clears isRefreshing and refreshError")
    func resetClearsRefreshingAndError() async {
        let store = ScreenStateStore<Int>()
        store.setData(1)
        await store.refresh { throw SampleError() }
        #expect(store.refreshError != nil)

        store.reset()

        #expect(store.state.isLoading)
        #expect(store.refreshError == nil)
        #expect(!store.isRefreshing)
    }

    @Test("reset(to:) drops a stale result from an operation that was already in flight")
    func resetDropsStaleResult() async {
        let store = ScreenStateStore<Int>()
        let gate = Gate()

        let staleTask = Task {
            await store.load {
                await gate.waitForOpen()
                return 1
            }
        }
        await gate.waitForStart()

        store.reset(to: .empty)
        #expect(store.state.isEmpty)

        await gate.open()
        await staleTask.value

        #expect(store.state.isEmpty)
    }

    // Also the audit for the Week 14 roadmap item on unnecessary
    // placeholder re-renders: `refresh(_:)`/`refreshCollection(_:)` only
    // set `isRefreshing` once `state` is confirmed `.data`, falling back
    // to `load(_:)`/`loadCollection(_:)` (which never touches it)
    // otherwise -- so `isRefreshing` can never be observed `true`
    // alongside `.empty`, `.loading`, or `.error`, and none of the three
    // default placeholders can ever be mid-refresh. See `isRefreshing`'s
    // doc comment in ScreenState.swift.
    @Test(
        "refresh(_:) falls back to load(_:) and never sets isRefreshing when there's no data yet",
        arguments: [ScreenState<Int>.empty, .loading, .error(SampleError())]
    )
    func refreshWithNoExistingDataFallsBackToLoad(startingState: ScreenState<Int>) async {
        let store = ScreenStateStore(startingState)
        await store.refresh { 7 }
        #expect(store.state == .data(7))
        #expect(!store.isRefreshing)
    }

    @Test(
        "refreshCollection(_:) falls back to loadCollection(_:) and never sets isRefreshing when there's no data yet",
        arguments: [ScreenState<[Int]>.empty, .loading, .error(SampleError())]
    )
    func refreshCollectionWithNoExistingDataFallsBackToLoad(startingState: ScreenState<[Int]>) async {
        let store = ScreenStateStore(startingState)
        await store.refreshCollection { [7] }
        #expect(store.state == .data([7]))
        #expect(!store.isRefreshing)
    }

    @Test("refresh(_:) keeps existing data on screen and sets isRefreshing while in flight")
    func refreshKeepsDataWhileInFlight() async {
        let store = ScreenStateStore<Int>()
        store.setData(1)
        let gate = Gate()

        let task = Task {
            await store.refresh {
                await gate.waitForOpen()
                return 2
            }
        }

        await gate.waitForStart()
        #expect(store.state == .data(1))
        #expect(store.isRefreshing)

        await gate.open()
        await task.value

        #expect(store.state == .data(2))
        #expect(!store.isRefreshing)
    }

    @Test("refresh(_:) drops a stale result and keeps isRefreshing true until the newest refresh finishes")
    func refreshDropsStaleResultAndKeepsRefreshingUntilNewestFinishes() async {
        let store = ScreenStateStore<Int>()
        store.setData(1)
        let staleGate = Gate()
        let freshGate = Gate()

        let staleTask = Task {
            await store.refresh {
                await staleGate.waitForOpen()
                return 2
            }
        }
        await staleGate.waitForStart()
        #expect(store.isRefreshing)

        let freshTask = Task {
            await store.refresh {
                await freshGate.waitForOpen()
                return 3
            }
        }
        await freshGate.waitForStart()

        // Let the stale refresh resolve first -- its result must be dropped,
        // and isRefreshing must stay true since the fresh refresh (the
        // current generation) hasn't finished yet.
        await staleGate.open()
        await staleTask.value

        #expect(store.state == .data(1))
        #expect(store.isRefreshing)

        await freshGate.open()
        await freshTask.value

        #expect(store.state == .data(3))
        #expect(!store.isRefreshing)
    }

    @Test("cancel() leaves state and refreshError untouched by a cancelled refresh(_:), but still clears isRefreshing")
    func cancelLeavesStateDuringRefresh() async {
        let store = ScreenStateStore<Int>()
        store.setData(1)
        let gate = Gate()

        let task = Task {
            await store.refresh {
                await gate.waitForOpen()
                return 2
            }
        }
        await gate.waitForStart()
        #expect(store.isRefreshing)

        store.cancel()
        await gate.open()
        await task.value

        #expect(store.state == .data(1))
        #expect(store.refreshError == nil)
        #expect(!store.isRefreshing)
    }

    @Test("refresh(_:) failure leaves old data in place and reports refreshError")
    func refreshFailureKeepsOldData() async {
        let store = ScreenStateStore<Int>()
        store.setData(1)

        await store.refresh { throw SampleError() }

        #expect(store.state == .data(1))
        #expect(store.refreshError is SampleError)
        #expect(!store.isRefreshing)
    }

    @Test("load(_:) clears a stale refreshError from a previous failed refresh")
    func loadClearsStaleRefreshError() async {
        let store = ScreenStateStore<Int>()
        store.setData(1)
        await store.refresh { throw SampleError() }
        #expect(store.refreshError != nil)

        await store.load { 2 }
        #expect(store.refreshError == nil)
    }

    @Test("refresh(_:) success clears a stale refreshError from a previous failed refresh")
    func refreshSuccessClearsStaleRefreshError() async {
        let store = ScreenStateStore<Int>()
        store.setData(1)
        await store.refresh { throw SampleError() }
        #expect(store.refreshError != nil)

        await store.refresh { 2 }
        #expect(store.refreshError == nil)
        #expect(store.state == .data(2))
        #expect(!store.isRefreshing)
    }

    @Test("refreshCollection(_:) maps a newly empty result to .empty")
    func refreshCollectionToEmpty() async {
        let store = ScreenStateStore<[Int]>()
        store.setData([1, 2, 3])

        await store.refreshCollection { [] }

        #expect(store.state.isEmpty)
        #expect(!store.isRefreshing)
    }

    @Test("preview(_:) pins the store to the given state")
    func previewPinsState() {
        #expect(ScreenStateStore<Int>.preview(.data(9)).state == .data(9))
    }

    @Test("previewLoading/previewEmpty are pinned to their state")
    func previewLoadingAndEmpty() {
        #expect(ScreenStateStore<Int>.previewLoading.state.isLoading)
        #expect(ScreenStateStore<Int>.previewEmpty.state.isEmpty)
    }

    @Test("previewData(_:) is pinned to .data(value)")
    func previewData() {
        #expect(ScreenStateStore<Int>.previewData(9).state == .data(9))
    }

    @Test("previewError(_:) is pinned to .error with the given message")
    func previewError() {
        let store = ScreenStateStore<Int>.previewError("Offline")
        #expect((store.state.error as? ScreenStatePreviewError)?.errorDescription == "Offline")
    }
}

/// A store seeded with a large `.data([Int])` collection that already has
/// slack reserved capacity, for tests confirming an append grows it in
/// place. A dedicated *synchronous* function rather than building the
/// seed array inline in an `async` test: a local var that's still
/// lexically in scope is kept alive across every `await` in the
/// enclosing function by Swift's async frame capture, regardless of its
/// last syntactic use, which would otherwise hold its own extra
/// reference to the same buffer throughout the very call being measured.
/// Returning from an ordinary synchronous function doesn't have that
/// problem -- `seed` is released on return, well before the caller
/// `await`s anything.
@MainActor
private func storeWithLargeSeedCollection() -> ScreenStateStore<[Int]> {
    var seed = [Int]()
    seed.reserveCapacity(20_000)
    seed.append(contentsOf: 0..<10_000)
    let store = ScreenStateStore<[Int]>()
    store.setData(seed)
    return store
}

/// The address of `store.state`'s `.data` payload's backing buffer, for
/// tests confirming an operation mutated it in place rather than copying
/// it. A dedicated function rather than inlining `guard case .data(let
/// value) = store.state` at the call site: that binding needs to be
/// released before whatever's being measured runs, and a local `guard
/// case` binding in the same `async` test function can otherwise linger
/// alive across an `await` in a debug build, holding an extra reference
/// that would force the very copy this is trying to detect.
@MainActor
private func bufferAddress(of store: ScreenStateStore<[Int]>) -> UInt {
    guard case .data(let value) = store.state else {
        fatalError("expected .data, got \(store.state)")
    }
    return value.withUnsafeBufferPointer { UInt(bitPattern: $0.baseAddress) }
}

/// Lets a test observe a `ScreenStateStore` in the middle of an in-flight
/// async operation instead of only before/after it, by suspending the
/// operation until the test explicitly releases it.
/// Internal (not `private`) so other test files in this target can reuse
/// it for the same "deterministically control when an async operation
/// resolves" need.
actor Gate {
    private var startContinuation: CheckedContinuation<Void, Never>?
    private var openContinuation: CheckedContinuation<Void, Never>?

    func waitForStart() async {
        await withCheckedContinuation { startContinuation = $0 }
    }

    func waitForOpen() async {
        startContinuation?.resume()
        startContinuation = nil
        await withCheckedContinuation { openContinuation = $0 }
    }

    func open() {
        openContinuation?.resume()
        openContinuation = nil
    }
}

/// Counts calls from concurrent/`@Sendable` contexts, e.g. `loadWithRetry(_:)`'s
/// `operation`, where a plain captured `var` isn't allowed.
private actor AttemptCounter {
    private(set) var count = 0

    func next() -> Int {
        count += 1
        return count
    }
}

@Suite("ScreenOpenSource")
struct ScreenOpenSourceTests {
    private enum AppScreen: Hashable {
        case home
        case settings
    }

    @Test("originatingScreen is set for push, pop, and presented")
    func originatingScreenForNavigationCases() {
        #expect(ScreenOpenSource.push(from: AppScreen.home).originatingScreen == .home)
        #expect(ScreenOpenSource.pop(from: AppScreen.settings).originatingScreen == .settings)
        #expect(ScreenOpenSource.presented(from: AppScreen.home).originatingScreen == .home)
    }

    @Test("originatingScreen is nil for deep link, shortcut, tab selection, and unknown")
    func originatingScreenForNonNavigationCases() {
        #expect(ScreenOpenSource<AppScreen>.deepLink(URL(string: "myapp://home")!).originatingScreen == nil)
        #expect(ScreenOpenSource<AppScreen>.shortcut(id: "new-note").originatingScreen == nil)
        #expect(ScreenOpenSource<AppScreen>.tabSelection.originatingScreen == nil)
        #expect(ScreenOpenSource<AppScreen>.unknown.originatingScreen == nil)
    }

    @Test("isPop is true only for .pop")
    func isPopHelper() {
        #expect(ScreenOpenSource.pop(from: AppScreen.home).isPop)
        #expect(!ScreenOpenSource.push(from: AppScreen.home).isPop)
        #expect(!ScreenOpenSource<AppScreen>.tabSelection.isPop)
    }

    @Test("Equatable compares by case and payload")
    func equatable() {
        #expect(ScreenOpenSource.push(from: AppScreen.home) == ScreenOpenSource.push(from: AppScreen.home))
        #expect(ScreenOpenSource.push(from: AppScreen.home) != ScreenOpenSource.push(from: AppScreen.settings))
        #expect(ScreenOpenSource.push(from: AppScreen.home) != ScreenOpenSource.pop(from: AppScreen.home))
        #expect(ScreenOpenSource<AppScreen>.tabSelection == ScreenOpenSource<AppScreen>.tabSelection)
    }

    @Test("Hashable values work in a Set")
    func hashable() {
        let sources: Set<ScreenOpenSource<AppScreen>> = [
            .push(from: .home),
            .push(from: .home),
            .pop(from: .home),
            .tabSelection,
        ]
        #expect(sources.count == 3)
    }
}
