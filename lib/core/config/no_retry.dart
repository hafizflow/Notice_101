/// Riverpod 3 retries failed providers automatically by default. The notices
/// screen wants a failure to surface at once as the Error state (with a
/// manual Retry), so providers that fetch opt out with `retry: noRetry`.
Duration? noRetry(int retryCount, Object error) => null;
