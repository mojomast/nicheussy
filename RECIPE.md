# Build Recipe: Niche

This project is a Zig 0.14 web app adapted from the tournament spec for Niche.

## Verify

```bash
zig build test --summary all
zig build --summary all
./zig-out/bin/niche --sample
./zig-out/bin/niche --serve 8080
```

## Structure

- `src/lib.zig` contains the role-habitat analysis engine.
- `src/main.zig` contains the CLI, local HTTP server, HTML dashboard, and JSON endpoints.
- `tests/test_integration.zig` checks end-to-end library behavior.

## Notes

The app intentionally uses only Zig stdlib. It stores no private work data and performs deterministic local analysis.
