import path from 'node:path';
import { defineConfig, devices } from '@playwright/test';

// The app under test: local `docker compose up` by default, or production.
const BASE_URL = process.env.BASE_URL ?? 'http://localhost:3000';
const isCI = !!process.env.CI;

export default defineConfig({
  testDir: './tests',
  snapshotPathTemplate: path.join(__dirname, '__screenshots__', '{testFileName}', '{arg}{ext}'),
  // The app shares one seeded database, so specs must not run concurrently.
  fullyParallel: false,
  workers: 1,
  forbidOnly: isCI,
  // No retries: a flaky test is a bug to fix, not a failure to hide.
  retries: 0,
  reporter: isCI
    ? [['list'], ['html', { open: 'never' }], ['github']]
    : [['list']],
  use: {
    baseURL: BASE_URL,
    trace: 'retain-on-failure',
    screenshot: 'only-on-failure',
  },
  expect: {
    toHaveScreenshot: {
      animations: 'disabled',
    },
  },
  // Visual specs compare against baselines of the freshly seeded DB, so they
  // run first as their own project; functional specs (which create data)
  // depend on it and run afterwards. Reset the DB before each full run.
  projects: [
    {
      name: 'visual',
      testMatch: /visual\.spec\.ts/,
      use: { ...devices['Desktop Chrome'] },
    },
    {
      name: 'chromium',
      testIgnore: /visual\.spec\.ts/,
      dependencies: ['visual'],
      use: { ...devices['Desktop Chrome'] },
    },
  ],
});
