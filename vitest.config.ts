import react from "@vitejs/plugin-react";
import path from "node:path";
import { defineConfig } from "vitest/config";

export default defineConfig({
  plugins: [react()],
  resolve: {
    alias: { "~": path.resolve(import.meta.dirname, "app/frontend") },
  },
  test: {
    environment: "jsdom",
    setupFiles: ["app/frontend/test/setup.ts"],
    include: ["app/frontend/**/*.test.{ts,tsx}"],
    css: false,
    // `npm run test:coverage` (CI). Only lib/ is gated: it holds the pure
    // offset, segmentation and overlap logic that must match the server
    // exactly, so every branch has a test. Components are covered by
    // behavior tests and e2e instead of a percentage.
    coverage: {
      provider: "v8",
      include: ["app/frontend/lib/**/*.ts"],
      exclude: ["app/frontend/lib/**/*.test.ts"],
      // Not coverage/: that is SimpleCov's, and Vitest empties its directory.
      reportsDirectory: "coverage/frontend",
      reporter: ["text", "html"],
      thresholds: { branches: 100, functions: 100, lines: 100, statements: 100 },
    },
  },
});
