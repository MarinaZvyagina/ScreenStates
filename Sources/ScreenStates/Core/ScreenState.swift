import Foundation
import Observation

/// The four canonical states of a screen: nothing to show yet, in flight,
/// showing data, or failed.
public enum ScreenState<Value> {
    case empty
    case loading
    case data(Value)
    case error(Error)
}

extension ScreenState {
    /// The wrapped value if the state is `.data`, otherwise `nil`.
    public var value: Value? {
        if case .data(let value) = self { value } else { nil }
    }

    /// The wrapped error if the state is `.error`, otherwise `nil`.
    public var error: Error? {
        if case .error(let error) = self { error } else { nil }
    }

    /// `true` while the state is `.loading`.
    public var isLoading: Bool {
        if case .loading = self { true } else { false }
    }

    /// `true` while the state is `.empty`.
    public var isEmpty: Bool {
        if case .empty = self { true } else { false }
    }

    /// `true` while the state is `.data`, completing the `isEmpty`/
    /// `isLoading` family — equivalent to `value != nil`, but reads more
    /// directly at a call site that only cares about the case, not the
    /// payload itself.
    public var isData: Bool {
        if case .data = self { true } else { false }
    }

    /// `true` while the state is `.error`, completing the `isEmpty`/
    /// `isLoading` family — equivalent to `error != nil`, but reads more
    /// directly at a call site that only cares about the case, not the
    /// wrapped error itself.
    public var isError: Bool {
        if case .error = self { true } else { false }
    }

    /// The same text the default placeholders announce to VoiceOver for
    /// this case, reusable by a fully custom placeholder that wants to
    /// announce transitions with the same wording instead of inventing its
    /// own. `nil` for `.data`, since at that point a custom placeholder's
    /// own content is what VoiceOver should read, not a transition
    /// announcement.
    ///
    /// For `.empty`, this is the default "Nothing Here" title — if your
    /// placeholder shows its own custom title instead (as
    /// ``ScreenStateDefaultEmptyView``'s `title` parameter allows), announce
    /// that title directly rather than this property, so VoiceOver matches
    /// what's actually on screen.
    public var accessibilityAnnouncement: String? {
        switch self {
        case .empty: return .screenStatesNothingHere
        case .loading: return .screenStatesLoading
        case .data: return nil
        case .error(let error):
            let title = if Self.isConnectivityError(error) {
                String.screenStatesConnectionIssue
            } else if Self.isServerError(error) {
                String.screenStatesServiceUnavailable
            } else {
                String.screenStatesSomethingWentWrong
            }
            return "\(title). \(Self.displayMessage(for: error))"
        }
    }

    /// `true` if `error` is a `URLError` indicating no network
    /// connectivity (`.notConnectedToInternet`, `.networkConnectionLost`)
    /// or a timed-out request (`.timedOut`) — the cases the default Error
    /// placeholders show a tailored "Connection Issue" treatment for
    /// instead of the generic one. Every other error, including other
    /// `URLError` codes, falls back to the generic treatment. A fully
    /// custom placeholder can use this for the same distinction.
    public static func isConnectivityError(_ error: Error) -> Bool {
        guard let urlError = error as? URLError else { return false }
        return [.notConnectedToInternet, .networkConnectionLost, .timedOut].contains(urlError.code)
    }

    /// `true` if `error` conforms to ``ScreenStateServerError`` with a
    /// `statusCode` in the 500-599 range — a 5xx-style server failure,
    /// distinct from ``isConnectivityError(_:)``'s transport-level check.
    /// Every other error, including a `ScreenStateServerError` with a
    /// non-5xx status code, falls back to the generic treatment. A fully
    /// custom placeholder can use this for the same distinction.
    public static func isServerError(_ error: Error) -> Bool {
        guard let serverError = error as? ScreenStateServerError else { return false }
        return (500...599).contains(serverError.statusCode)
    }

    /// The message to show for `error`: its ``ScreenStateDisplayableError/displayMessage``
    /// when it conforms to that protocol, otherwise `localizedDescription`.
    /// The default Error placeholders use this instead of
    /// `error.localizedDescription` directly, so adopting
    /// ``ScreenStateDisplayableError`` on your own error types is enough to
    /// change what they show, with no call-site changes needed.
    public static func displayMessage(for error: Error) -> String {
        (error as? ScreenStateDisplayableError)?.displayMessage ?? error.localizedDescription
    }

    /// Transforms the wrapped value with `transform` if the state is
    /// `.data`, leaving every other case untouched — the `.data` case of
    /// `Optional.map`.
    ///
    /// ```swift
    /// let titles: ScreenState<[String]> = state.map { articles in articles.map(\.title) }
    /// ```
    public func map<NewValue>(_ transform: (Value) -> NewValue) -> ScreenState<NewValue> {
        switch self {
        case .empty: .empty
        case .loading: .loading
        case .data(let value): .data(transform(value))
        case .error(let error): .error(error)
        }
    }

    /// Transforms the wrapped value into a whole new `ScreenState` with
    /// `transform` if the state is `.data`, leaving every other case
    /// untouched — the `.data` case of `Optional.flatMap`, useful when the
    /// transform itself might produce `.empty` (e.g. after filtering a
    /// collection down to nothing).
    ///
    /// ```swift
    /// let filtered: ScreenState<[Article]> = state.flatMap { articles in
    ///     let unread = articles.filter { !$0.isRead }
    ///     return unread.isEmpty ? .empty : .data(unread)
    /// }
    /// ```
    public func flatMap<NewValue>(_ transform: (Value) -> ScreenState<NewValue>) -> ScreenState<NewValue> {
        switch self {
        case .empty: .empty
        case .loading: .loading
        case .data(let value): transform(value)
        case .error(let error): .error(error)
        }
    }
}

extension ScreenState: Equatable where Value: Equatable {
    public static func == (lhs: ScreenState<Value>, rhs: ScreenState<Value>) -> Bool {
        switch (lhs, rhs) {
        case (.empty, .empty), (.loading, .loading):
            true
        case let (.data(lhsValue), .data(rhsValue)):
            lhsValue == rhsValue
        case let (.error(lhsError), .error(rhsError)):
            (lhsError as NSError) == (rhsError as NSError)
        default:
            false
        }
    }
}

/// Hashes consistently with the `Equatable` conformance above: the
/// `.error` case hashes the same `NSError` bridge `==` compares against,
/// and every case combines a distinct discriminator first so `.empty` and
/// `.loading` (which wrap no payload to hash) don't collide.
extension ScreenState: Hashable where Value: Hashable {
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .empty:
            hasher.combine(0)
        case .loading:
            hasher.combine(1)
        case .data(let value):
            hasher.combine(2)
            hasher.combine(value)
        case .error(let error):
            hasher.combine(3)
            hasher.combine(error as NSError)
        }
    }
}

/// Unconditional (not `Value`-constrained), unlike `Equatable`/`Hashable`
/// above: `\(value)` works for any `Value` via Swift's default string
/// interpolation, with no `CustomStringConvertible` requirement. `.data`
/// special-cases a `Collection` payload to print its count instead of the
/// collection's own (potentially very long) default description — the
/// common case this is actually useful for, e.g. in `po state`/breakpoint
/// output or a log line.
extension ScreenState: CustomDebugStringConvertible {
    public var debugDescription: String {
        switch self {
        case .empty:
            ".empty"
        case .loading:
            ".loading"
        case .data(let value):
            if let collection = value as? any Collection {
                ".data(\(collection.count) item\(collection.count == 1 ? "" : "s"))"
            } else {
                ".data(\(value))"
            }
        case .error(let error):
            ".error(\(error))"
        }
    }
}

extension ScreenState: Sendable where Value: Sendable {}

/// An `@Observable` holder of a screen's ``ScreenState``, driving both
/// SwiftUI and UIKit consumers from a single source of truth.
///
/// ```swift
/// let store = ScreenStateStore<[Article]>()
/// await store.load { try await api.fetchArticles() }
/// ```
///
/// If a second `load`/`refresh`/`loadWithRetry`/`loadNextPage` call starts
/// before an earlier one has finished, only the most recently started
/// call's result is ever applied — an earlier, now-stale response landing
/// late can't overwrite state a newer call already produced. Call
/// ``cancel()`` to stop whichever one is currently running without waiting
/// for it to resolve.
@MainActor
@Observable
public final class ScreenStateStore<Value>: Sendable {
    public private(set) var state: ScreenState<Value>

    /// `true` while ``refresh(_:)`` or ``refreshCollection(_:)`` is fetching
    /// in the background with the previous data still shown in `state`.
    ///
    /// Both only ever set this `true` once they've confirmed `state` is
    /// already `.data` (falling back to ``load(_:)``/``loadCollection(_:)``
    /// otherwise, which never touches it) — so `isRefreshing` and
    /// `refreshError` are never observed while `state` is `.empty`,
    /// `.loading`, or `.error`. None of the three default placeholders can
    /// ever be on screen while either is active, so a parent view that
    /// reads both in the same `body` (e.g. to show a refresh toast
    /// alongside a ``ScreenStateView``) never has a *placeholder*
    /// re-rendered by `isRefreshing`/`refreshError` changing — only
    /// whatever renders the `.data` case could be.
    public private(set) var isRefreshing = false

    /// The error from the most recently failed ``refresh(_:)`` or
    /// ``refreshCollection(_:)``. `state` is left untouched by a refresh
    /// failure — the last good data stays on screen — so this is the only
    /// way to learn a background refresh failed. Cleared at the start of the
    /// next load or refresh.
    public private(set) var refreshError: Error?

    /// `true` while ``loadNextPage(_:)`` is fetching another page in the
    /// background, with the existing pages still shown in `state`.
    public private(set) var isLoadingNextPage = false

    /// The error from the most recently failed ``loadNextPage(_:)``,
    /// mirroring ``refreshError``. `state` is left untouched by a failed
    /// page fetch — the pages already loaded stay on screen — so this is
    /// the only way to learn a page fetch failed. Cleared at the start of
    /// the next `loadNextPage(_:)` call.
    public private(set) var loadNextPageError: Error?

    /// Bumped by every `load`/`refresh`/`loadWithRetry` call; a call whose
    /// token no longer matches once its operation resolves knows a newer
    /// call has since started, and drops its own result instead of applying
    /// it.
    private var generation = 0

    /// The `Task` currently running a `load`/`loadCollection`/`refresh`/
    /// `refreshCollection`/`loadWithRetry` call, if any; what ``cancel()``
    /// cancels. `nonisolated(unsafe)` so `deinit` (always non-isolated) can
    /// cancel it too — safe since `Task` is `Sendable` and `Task.cancel()`
    /// can be called from any context. `@ObservationIgnored` since it's
    /// bookkeeping, not anything a view should re-render on.
    @ObservationIgnored
    private nonisolated(unsafe) var currentTask: Task<Void, Never>?

    public init(_ initial: ScreenState<Value> = .loading) {
        state = initial
    }

    /// Cancels `currentTask` as a last-resort safety net, mirroring
    /// ``cancel()``, in case something is ever still tracked here by the
    /// time the store itself is deallocated. In practice `load`/`refresh`/
    /// etc. already await their own task to completion before returning, so
    /// `currentTask` is normally already finished by the time `deinit` runs
    /// — this guards against that assumption changing later, for free.
    deinit {
        currentTask?.cancel()
    }

    private func beginOperation() -> Int {
        generation += 1
        return generation
    }

    private func isCurrent(_ token: Int) -> Bool {
        token == generation
    }

    /// Cancels whatever `load`/`loadCollection`/`refresh`/
    /// `refreshCollection`/`loadWithRetry` call is currently in flight, if
    /// any. `state` (and `isRefreshing`/`refreshError`) are left exactly as
    /// they were — cancelling never surfaces a `CancellationError` through
    /// `state`, unlike letting `operation` itself fail.
    public func cancel() {
        currentTask?.cancel()
    }

    /// Snaps the store back to `state` (`.loading` by default), outside of
    /// a `load`/`refresh` call — useful for a full sign-out/reset flow,
    /// where whatever the store was showing or fetching no longer applies.
    ///
    /// Cancels whatever operation is currently in flight (as ``cancel()``
    /// does) and clears `isRefreshing`/`refreshError`, so nothing stale can
    /// land and overwrite `state` after the reset.
    public func reset(to state: ScreenState<Value> = .loading) {
        _ = beginOperation()
        cancel()
        isRefreshing = false
        refreshError = nil
        self.state = state
    }

    public func setLoading() {
        state = .loading
    }

    public func setEmpty() {
        state = .empty
    }

    /// When `Value: Equatable`, a conditional overload below skips this
    /// assignment entirely if `value` equals the current `.data` payload,
    /// avoiding a redundant `@Observable` invalidation.
    public func setData(_ value: Value) {
        state = .data(value)
    }

    public func setError(_ error: Error) {
        state = .error(error)
    }

    /// Runs `operation`, showing `.loading` while it's in flight and
    /// mapping its outcome to `.data` or `.error`.
    public func load(_ operation: @escaping @Sendable () async throws -> Value) async {
        let token = beginOperation()
        refreshError = nil
        setLoading()
        let task = Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let value = try await operation()
                guard !Task.isCancelled, self.isCurrent(token) else { return }
                self.setData(value)
            } catch {
                guard !Task.isCancelled, self.isCurrent(token) else { return }
                self.setError(error)
            }
        }
        currentTask = task
        await task.value
    }

    /// Like ``load(_:)``, but keeps any data already in `state` on screen
    /// while `operation` runs instead of switching to `.loading` — the
    /// pattern behind pull-to-refresh, where the list shouldn't disappear
    /// while it's being refetched. ``isRefreshing`` is `true` for the
    /// duration. On success `state` is replaced as usual; on failure `state`
    /// is left alone and the error is reported via ``refreshError`` instead.
    ///
    /// Falls back to ``load(_:)`` when there's no data yet to preserve.
    public func refresh(_ operation: @escaping @Sendable () async throws -> Value) async {
        guard state.value != nil else {
            await load(operation)
            return
        }
        let token = beginOperation()
        refreshError = nil
        isRefreshing = true
        defer { if isCurrent(token) { isRefreshing = false } }
        let task = Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let value = try await operation()
                guard !Task.isCancelled, self.isCurrent(token) else { return }
                self.setData(value)
            } catch {
                guard !Task.isCancelled, self.isCurrent(token) else { return }
                self.refreshError = error
            }
        }
        currentTask = task
        await task.value
    }

    /// Like ``load(_:)``, but retries a failing `operation` instead of
    /// settling into `.error` after the first failure. `state` stays
    /// `.loading` across every attempt; only the final failure (once
    /// `maxAttempts` is reached) or a success changes it.
    ///
    /// `backoff` is called with the attempt number that just failed (`1` for
    /// the first failure, `2` for the second, …) and returns how long to
    /// wait before trying again; the default doubles from one second.
    /// Cancelling via ``cancel()`` stops retrying and leaves `state`
    /// untouched, the same as every other call.
    public func loadWithRetry(
        maxAttempts: Int = 3,
        backoff: @escaping (Int) -> Duration = { attempt in .seconds(1 << (attempt - 1)) },
        _ operation: @escaping @Sendable () async throws -> Value
    ) async {
        let token = beginOperation()
        refreshError = nil
        setLoading()
        let task = Task { @MainActor [weak self] in
            guard let self else { return }
            var attempt = 1
            while true {
                do {
                    let value = try await operation()
                    guard !Task.isCancelled, self.isCurrent(token) else { return }
                    self.setData(value)
                    return
                } catch {
                    guard !Task.isCancelled, self.isCurrent(token) else { return }
                    guard attempt < maxAttempts else {
                        self.setError(error)
                        return
                    }
                    do {
                        try await Task.sleep(for: backoff(attempt))
                    } catch {
                        return  // cancelled while waiting -- leave state as-is
                    }
                    guard !Task.isCancelled, self.isCurrent(token) else { return }
                    attempt += 1
                }
            }
        }
        currentTask = task
        await task.value
    }
}

extension ScreenStateStore where Value: Collection {
    /// Like ``load(_:)``, but maps an empty result to `.empty` instead of
    /// `.data` — convenient when `Value` is a list of items to display.
    public func loadCollection(_ operation: @escaping @Sendable () async throws -> Value) async {
        let token = beginOperation()
        refreshError = nil
        setLoading()
        let task = Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let result = try await operation()
                guard !Task.isCancelled, self.isCurrent(token) else { return }
                self.state = result.isEmpty ? .empty : .data(result)
            } catch {
                guard !Task.isCancelled, self.isCurrent(token) else { return }
                self.setError(error)
            }
        }
        currentTask = task
        await task.value
    }

    /// Like ``refresh(_:)``, but maps an empty result to `.empty` instead of
    /// `.data`, matching ``loadCollection(_:)``.
    public func refreshCollection(_ operation: @escaping @Sendable () async throws -> Value) async {
        guard state.value != nil else {
            await loadCollection(operation)
            return
        }
        let token = beginOperation()
        refreshError = nil
        isRefreshing = true
        defer { if isCurrent(token) { isRefreshing = false } }
        let task = Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let result = try await operation()
                guard !Task.isCancelled, self.isCurrent(token) else { return }
                self.state = result.isEmpty ? .empty : .data(result)
            } catch {
                guard !Task.isCancelled, self.isCurrent(token) else { return }
                self.refreshError = error
            }
        }
        currentTask = task
        await task.value
    }
}

extension ScreenStateStore where Value: RangeReplaceableCollection {
    /// Fetches another page with `operation` and appends it to the
    /// existing `.data` collection instead of replacing `state` — the
    /// pagination counterpart of ``refresh(_:)`` keeping data on screen
    /// while a background fetch runs. ``isLoadingNextPage`` is `true` for
    /// the duration. On failure `state` is left alone and the error is
    /// reported via ``loadNextPageError`` instead, so the pages already
    /// loaded aren't discarded just because the next one failed. Guarded
    /// against the same overlapping-call race as `load`/`refresh`: if a
    /// second `loadNextPage(_:)` (or any other `load`/`refresh`-family
    /// call) starts before this one's `operation` resolves, this call's
    /// result is silently dropped instead of applied.
    ///
    /// Requires `state` to already be `.data` — call `loadCollection(_:)`
    /// first for the initial page. Does nothing if `state` isn't `.data`.
    public func loadNextPage(_ operation: @escaping @Sendable () async throws -> Value) async {
        guard case .data = state else { return }
        let token = beginOperation()
        loadNextPageError = nil
        isLoadingNextPage = true
        defer { if isCurrent(token) { isLoadingNextPage = false } }
        let task = Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let nextPage = try await operation()
                guard !Task.isCancelled, self.isCurrent(token) else { return }
                self.state.appendNextPage(nextPage)
            } catch {
                guard !Task.isCancelled, self.isCurrent(token) else { return }
                self.loadNextPageError = error
            }
        }
        currentTask = task
        await task.value
    }
}

extension ScreenState where Value: RangeReplaceableCollection {
    /// Appends `page` to this state's `.data` payload in place, without
    /// the copy-on-write copy `var combined = value; combined.append(...)`
    /// would force while this enum itself still holds the only other
    /// reference to `value`'s storage for the whole duration of the
    /// append. Momentarily dropping that reference via `self = .empty`
    /// first makes the local `value` binding its sole owner, so the
    /// append below mutates in place instead of copying the entire
    /// existing collection on every call. Does nothing if `self` isn't
    /// `.data`.
    fileprivate mutating func appendNextPage(_ page: Value) {
        guard case .data(var value) = self else { return }
        self = .empty
        value.append(contentsOf: page)
        self = .data(value)
    }
}

extension ScreenStateStore where Value: Equatable {
    /// Skips reassigning `state` entirely when `value` equals the current
    /// `.data` payload — `@Observable` invalidates observers on every
    /// write to a tracked property regardless of whether the new value is
    /// actually different, so an app that calls `setData(_:)` with data
    /// it already has (e.g. from a duplicate notification) would
    /// otherwise trigger an unnecessary re-render for no visible change.
    public func setData(_ value: Value) {
        if case .data(let current) = state, current == value { return }
        state = .data(value)
    }
}
