/// Lets an error type expose the HTTP status code behind it, so
/// ``ScreenState/isServerError(_:)`` can recognize a 5xx-style server
/// failure distinct from a connectivity problem — `URLError` has no
/// status-code concept of its own (a non-2xx response completes
/// successfully at the `URLSession` level; only your own API layer sees
/// the status code), so this is the hook for surfacing it.
///
/// ```swift
/// struct APIError: ScreenStateServerError {
///     let statusCode: Int
/// }
///
/// store.setError(APIError(statusCode: 503))
/// ```
///
/// A type can conform to both this and ``ScreenStateDisplayableError`` —
/// the two are independent: one says *which* kind of error this is, the
/// other says *what message* to show for it.
public protocol ScreenStateServerError: Error {
    /// The HTTP status code behind this error.
    var statusCode: Int { get }
}
