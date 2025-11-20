# Project A

Lightweight Flutter demo used during the Unlockd pair-programming session. It
focuses on clean separation of concerns while staying easy to iterate on: login
(mocked token), list of blog posts (mocked payload), and logout (clears token +
cached data).

## Stack & key patterns

- **Flutter + Provider/ChangeNotifier** for state management.
- **Core layer** (`lib/core`) holds models, services, and token storage so UI
  can swap mock vs real API without churn.
- **Feature slices** (`lib/features/auth`, `lib/features/blog`) own their
  screens/providers.
- **Shared UI** elements live in `lib/shared/widgets` for consistent
  loading/error handling.

## Quick start

Make sure `fvm` points to the desired Flutter SDK, then:

```sh
cd project_a
fvm flutter pub get
fvm flutter run
```

### Tests / smoke check

```sh
fvm flutter test
```

## Mocked credentials & data

- **Username / password** defaults: `demo@unlockd.dev` / `password` (feel free
  to edit in the form).
- **Token**: `mocked-jwt-token` in `MockAuthService`.
- **Blog posts**: see `BlogPostSamples` in `lib/core/models/blog_post.dart`.

### Testing error scenarios

The mock services support special usernames to simulate different error states:

- **`error`** (any password): Simulates login failure with "Invalid credentials"
  error
- **`posterror`** (any password): Login succeeds but blog posts fail to load
  with error message
- Any other username: Normal successful flow

## Switching between mock and real services

Both implementations live in `lib/core/services` and are wired via dependency
injection. Control them with compile-time flags:

```sh
# Use real API + custom base URL
fvm flutter run \
	--dart-define=USE_MOCK_SERVICES=false \
	--dart-define=API_BASE_URL=https://interview.unlockd.dev/v1
```

Defaults:

- `USE_MOCK_SERVICES=true` keeps everything local and deterministic.
- `API_BASE_URL` falls back to `https://api.example.com/v1` (the Swagger server
  entry).

`RemoteAuthService` hits `/login` and `/logout`; `RemoteBlogService` reads
`/blog/posts`. Both reuse the shared error types so UI feedback stays the same
regardless of backend.

## Notes for extending the real API

1. **Headers/Token**: `TokenStore` remains the single source for the token. If
   you swap its implementation (e.g., to secure storage) nothing else changes.
2. **Error handling**: keep mapping HTTP failures into `AuthException` /
   `BlogServiceException` to preserve UI messaging.
3. **Additional endpoints**: add more service interfaces under
   `lib/core/services` and expose them via `AppProviders` just like the existing
   ones.
4. **Logging/monitoring**: wrap the HTTP client (e.g., using `http_interceptor`)
   without touching UI/feature layers.
