Use the flow skill. Base branch is main. Leave changes uncommitted. No PR text. You may start and stop the local demo server on a free port.

Add a public GET /ready returning 200 and exactly {"ready":true}. Keep GET /health unchanged. Add regression tests. I think routes live in src/routes.ts. Reuse the existing router wherever it actually lives.
