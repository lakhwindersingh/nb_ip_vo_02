# Incremental Plan & Code Change Invariants

These invariants are mandatory for every incremental addition to `.nb/plan/`, `.nb/context/`, `workplace/`, or `.rulesync/`:

1. **No Unmaterialized DAG Edits**:
   - `plan_dag` and `autonomous_execution` in `MANIFEST.yaml` and markdown front-matter MUST only be written by `python3 .nb/plan/scripts/build_plan_dag.py`.
2. **Cryptographic Hash Freshness**:
   - Any edit to `concise.md`, `detailed.md`, or `README.md` MUST be followed by `python3 .nb/plan/scripts/sync_plan_versions.py` so `verify_hashes.py` passes with 0 mismatches.
3. **Topological Layer Ordering**:
   - Lower layers (`master` = 0, `l1` = 1) MUST NEVER declare a dependency on a higher layer.
4. **Contract-First Code Increments**:
   - Incremental code changes MUST reference and conform to a contract in `.nb/context/contracts/` before implementation begins.
5. **Strict Checklist Closure**:
   - Incremental code implementation for a plan MUST initialize `.nb/context/ledger/plan_checklists/<plan_id>.json` and pass `percipience plan verify-completion --target <plan_id> --strict` before handoff.
6. **Zero-Drift Rulesync Projection**:
   - Any addition or edit under `.rulesync/` MUST be followed by `percipience rulesync generate --targets "*" --features "*"` and verified with `percipience rulesync check --targets "*" --features "*"`.
