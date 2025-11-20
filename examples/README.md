# Examples

This directory shows a minimal, data‑agnostic demonstration.

- `src-sample/` — tiny fake project tree
- `freq-sample.tsv` — counts + paths

Run a rehearsal (no writing):

```bash
./bin/build-subtrees \
  --src-root examples/src-sample \
  --input examples/freq-sample.tsv \
  --dry-run
````

Then actually copy:

```bash
./bin/build-subtrees \
  -s examples/src-sample \
  -i examples/freq-sample.tsv
```

You should see `gte01`, `gte02`, `gte03` created in your current directory with the expected mirrored paths.

