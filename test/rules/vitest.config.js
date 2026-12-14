import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    // One shared emulator: run test files one after another.
    fileParallelism: false,
    testTimeout: 15000,
    hookTimeout: 30000,
  },
});
