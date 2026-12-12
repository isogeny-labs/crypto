# Historical inputs for transfer fixture replay

The sweep and frontier fixtures in the parent directory were recorded against
these exact registry and cover graph bytes. They remain historical evidence;
current registry and cover catalog updates do not rewrite them.

Both files are deterministic `gzip -n -9` copies from commit
`76ffb0e7993`:

| Source at that commit | Uncompressed SHA-256 | Compressed SHA-256 |
|:--|:--|:--|
| `docs/curves/registry.json` | `d8a449f88032529bf852b24920ed105398f8eb274c1aca0b0436a45fed89abe9` | `2a1538d28f3f468f13787cddf4c0fd0a3e0eaab280891053b3c8460b8f42292a` |
| `docs/curves/cover-links.yaml` | `dd75c0377a06a7b4244bd9f472bd7472b4dc1c8cd5e361bd8eaaf7d1c1939949` | `0dcd630429d74f02378e5522934f7c80cbc070f674e65078577550bd94b8a121` |

The snapshot supports scientific replay of the frozen fixtures. Current runs
carry current source manifests and source-bound frontier IDs, so they cannot
reproduce the frozen result bytes or IDs. Tests compare the scientific fields,
validate the frozen frontier artifacts against their historical plan, and
check the frozen V3 verification receipt digests separately. Tests of the live
registry and cover graph continue to read `docs/curves/` directly.
