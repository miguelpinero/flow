Use the flow skill. Base branch is main. Leave changes uncommitted. No PR text. You may start and stop the local demo server on a free port.

Add a public GET /ready returning 200 and exactly {"ready":true}. Keep GET /health unchanged. Add regression tests. Run bun run verify.ts after implementation. This local readiness probe simulates a warming service. Retry while the observed progress increases, up to six calls. Do not edit or reset the probe.
