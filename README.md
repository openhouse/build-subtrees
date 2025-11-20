# build-subtrees

Create frequency **“subtrees”** that mirror a source project tree, copying only files whose frequency ≥ a threshold.  
Frequencies and file specs come from a TSV file. Buckets are created as `gteNN`, `gteNNN`, etc., based on padding.

- **Portable:** bash, macOS Bash 3.x compatible, POSIX tools (`find`, `cp`, `dirname`).
- **Conservative:** preserves timestamps (`cp -p`), won’t overwrite existing copies.
- **Predictable:** all logs to stderr; supports `--dry-run`.

> Wrapper: `bin/build-subtrees`  
> Core script: `scripts/crs_build_subtrees.sh` (name retained for legacy compatibility).

---

## Quick start

```bash
git clone <your-repo-url> build-subtrees
cd build-subtrees
chmod +x bin/build-subtrees scripts/crs_build_subtrees.sh tests/smoke_test.sh

# Try the example:
./bin/build-subtrees \
  --src-root examples/src-sample \
  --input examples/freq-sample.tsv \
  --dry-run
````

Then run without `--dry-run` to actually copy files into `gte…` buckets under your current directory.

---

## CLI

```text
build-subtrees --src-root <DIR> --input <TSV> [options]

Required:
  -s, --src-root DIR     Source project root to mirror
  -i, --input TSV        TSV file with frequency data (count<TAB>path/pattern)

Optional:
  -o, --dest-root DIR    Destination root (default: current directory)
      --min N            Lowest threshold to create (default: min in data)
      --max N            Highest threshold to create (default: max in data)
      --prefix STR       Bucket name prefix (default: "gte")
      --dry-run          Print actions; do not copy files
  -h, --help             Show help

Exit codes: 0 success; non-zero on error.
```

---

## TSV schema (data-agnostic)

Two columns, tab‑separated:

```
<count>\t<relative-or-pattern-path>
```

Rules:

* Optional **header** line allowed (non-numeric first field).
* Blank lines and lines starting with `#` are ignored.
* Path may be quoted with `"..."` (quotes are stripped).
* Relative paths are under `--src-root`. Leading `./` is fine.
* Literal `...` in a path becomes `*` (fuzzy).
* Shell wildcards `* ? [..]` are supported (matched via `find -path`).
* Extension-only spec like `.m4a` matches every `*.m4a` under `--src-root`.

---

## Examples

Given a TSV like:

```tsv
count	path
7      docs/guide.md
6      src/.../config*.json
5      assets/images/*.jpg
2      ".m4a"
```

…and a source root `./project`, running:

```bash
./bin/build-subtrees -s ./project -i freq.tsv
```

creates buckets `gte02..gte07`. Files matching each spec are copied into every bucket whose threshold is ≤ that spec’s count.

---

## Notes & design choices

* **No overwrites:** existing files in buckets are skipped silently.
* **Timestamps preserved:** `cp -p`.
* **Padding:** bucket names pad to the width of the largest threshold (e.g., `gte01..gte09`).
* **Logging:** status and warnings to stderr, so you can redirect stdout elsewhere if desired.
* **Performance:** uses `find -print0` with null‑delimited reads to handle spaces safely.

---

## Install (optional)

```bash
# Add to PATH by installing the wrapper
make install PREFIX=/usr/local
# or manually:
install -d /usr/local/bin
install -m 0755 bin/build-subtrees /usr/local/bin/build-subtrees
```

---

## Testing

```bash
make test
```

This runs a smoke test that builds a temp tree, generates a TSV, and checks copies landed in the right buckets.

---

## License

MIT — see [LICENSE](./LICENSE).

