import { test, expect, Page } from '@playwright/test';

const STRONG = 'Str0ng!Pass';

async function mockLogin(page: Page, status: number, body: object) {
  await page.route('**/api/login', (route) =>
    route.fulfill({ status, contentType: 'application/json', body: JSON.stringify(body) }),
  );
}

test.beforeEach(async ({ page }) => {
  await page.goto('/');
  await expect(page.getByTestId('login-button')).toBeVisible();
});

// Focus first (click) so Flutter attaches its editing state, then fill.
async function fillField(page: Page, testId: string, value: string) {
  const input = page.getByTestId(testId).locator('input');
  await input.click();
  await input.fill(value);
}

async function fill(page: Page, username: string, password: string) {
  await fillField(page, 'username-input', username);
  await fillField(page, 'password-input', password);
}

// Flutter handles DOM input events asynchronously, so a very fast click can
// validate stale text. Retry click + assertion until the UI settles.
async function submitAndExpect(page: Page, assertion: () => Promise<void>) {
  await expect(async () => {
    await page.getByTestId('login-button').click();
    await assertion();
  }).toPass({ timeout: 10_000 });
}

test('shows login form', async ({ page }) => {
  await expect(page.getByTestId('login-title')).toHaveText('Login');
  await expect(page.getByTestId('username-input')).toBeVisible();
  await expect(page.getByTestId('password-input')).toBeVisible();
});

test('username and password are required', async ({ page }) => {
  await page.getByTestId('login-button').click();
  await expect(page.getByTestId('username-input')).toContainText('Username is required');
  await expect(page.getByTestId('password-input')).toContainText('Password is required');
});

for (const weak of ['sh0rt!A', 'alllowercase1!', 'ALLUPPERCASE1!', 'NoNumber!!', 'NoSpecial123']) {
  test(`rejects weak password: ${weak}`, async ({ page }) => {
    await fill(page, 'somkiat', weak);
    await submitAndExpect(page, () =>
      expect(page.getByTestId('password-input')).toContainText('Password must be at least 8 characters', { timeout: 1000 }));
  });
}

test('login success with mocked API', async ({ page }) => {
  await mockLogin(page, 200, { message: 'Welcome somkiat' });
  const req = page.waitForRequest('**/api/login');
  await fill(page, 'somkiat', STRONG);
  await submitAndExpect(page, () =>
    expect(page.getByTestId('login-success')).toHaveText('Welcome somkiat', { timeout: 1000 }));
  expect((await req).postDataJSON()).toEqual({ username: 'somkiat', password: STRONG });
});

test('login failure with mocked API (401)', async ({ page }) => {
  await mockLogin(page, 401, { message: 'Invalid username or password' });
  await fill(page, 'somkiat', STRONG);
  await submitAndExpect(page, () =>
    expect(page.getByTestId('login-error')).toHaveText('Invalid username or password', { timeout: 1000 }));
});

test('network error is handled', async ({ page }) => {
  await page.route('**/api/login', (route) => route.abort());
  await fill(page, 'somkiat', STRONG);
  await submitAndExpect(page, () =>
    expect(page.getByTestId('login-error')).toHaveText('Network error', { timeout: 1000 }));
});
