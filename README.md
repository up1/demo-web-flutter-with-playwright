# Flutter Web Login + Playwright

Flutter web login app ([web_login/](web_login/)) tested end-to-end with Playwright ([tests/](tests/)).

- Login with username and password (both required)
- Strong password: at least 8 characters with upper, lower, number and special character
- Login calls `POST /api/login`, which is mocked in tests
- Widgets use `Semantics(identifier: ...)` so Playwright can use `getByTestId(...)`
  * https://docs.flutter.dev/ui/accessibility/web-accessibility

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable, Dart ^3.13)
- Node.js 18+

## Setup

```bash
# Install Playwright and the static web server
npm install
npx playwright install chromium

# Install Flutter dependencies
cd web_login
flutter pub get
cd ..
```

## Build

```bash
cd web_login
flutter build web
cd ..
```

Output goes to `web_login/build/web`.

## Start the app

Option 1: serve the production build

```bash
npx http-server web_login/build/web -p 8080
```

Option 2: development mode with hot reload

```bash
cd web_login
flutter run -d chrome
```

Open http://localhost:8080 (option 1).

Note: there is no real backend. Clicking Login without a mock shows "Network error".

## Test

### Playwright (end-to-end)

```bash
npx playwright test
```

`playwright.config.ts` runs `flutter build web` and starts the server on port 8080 automatically (`webServer`), so you don't need to start the app first.

```bash
npx playwright test --ui            # interactive UI mode
npx playwright test --headed        # watch the browser
npx playwright show-report          # open the HTML report
```

The login API is mocked in the tests with `page.route('**/api/login', ...)`.

### Flutter (unit and widget)

```bash
cd web_login
flutter test
```

The API is mocked with `MockClient` from `package:http/testing.dart`.

## Testability with Semantics

Flutter web renders to a canvas, so Playwright needs the semantics tree.
The app enables it in [main.dart](web_login/lib/main.dart) with `SemanticsBinding.instance.ensureSemantics()`.
`Semantics(identifier: 'x')` is rendered as the `flt-semantics-identifier` attribute, and `playwright.config.ts` sets `testIdAttribute` to that attribute.

| Identifier | Element |
| --- | --- |
| `login-title` | Page heading |
| `username-input` | Username field (error text appears inside) |
| `password-input` | Password field (error text appears inside) |
| `toggle-password` | Show/hide password button |
| `login-button` | Login button |
| `login-success` | Success message |
| `login-error` | API error message |

```ts
await page.getByTestId('username-input').locator('input').fill('somkiat');
await page.getByTestId('login-button').click();
await expect(page.getByTestId('login-success')).toBeVisible();
```
