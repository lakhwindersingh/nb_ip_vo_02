---
capability_rating: "Master"
plan_type: "master_parent_plan"
plan_id: "master_parent_free_community"
name: "Parent Master Context Engineering Plan (Free Community Edition)"
parent_master_plan: ".nb/plan/master/parent-master-plan/detailed.md"
tier_mapping:
  tier_0: "Platform Genesis & Core Tooling (.nb/config/, .nb/core/)"
  tier_1: "System Invariants, Architecture Blueprints & Schemas (.nb/context/)"
  tier_2: "Community Domain Rules & Wire Contracts (.nb/context/contracts/, .nb/context/rules/)"
  tier_3: "Specialist Subagents & Delivery Workflows (.nb/agentic/custom/agents/, .nb/agentic/custom/workflows/)"
  tier_4: "Workspace Execution & Community Automated Testing (workplace/)"
model_tiering_policy:
  provider_agnostic: true
  tier_a_model: "claude-3-7-sonnet / pro"
  tier_b_model: "claude-3-5-haiku / flash"
  tier_a_reference_models: ["claude-3-7-sonnet", "gemini-2.0-pro", "gpt-4o", "deepseek-r1"]
  tier_b_reference_models: ["claude-3-5-haiku", "gemini-2.0-flash", "gpt-4o-mini"]
environment_toolchain:
  rust_edition: "2021 (>= 1.80.0)"
  cargo_workspaces: true
  compilation_target: "single static binary .nb/bin/percipience"
  package_manager: "cargo"
  dependency_specs: ["Cargo.toml"]
shared_infrastructure:
  - "Single Canonical Binary (.nb/bin/percipience)"
  - "Tamper-Evident Merkle State Hash Chain (.nb/context/ledger/context_ledger.yaml)"
  - "High-Efficiency AST Token Reduction Engine"
  - "Single-Attempt Bounded Self-Repair & Autonomous Workspace Hygiene"
  - "Attested Multi-Agent Handover & Persistent Delivery Spooling"
maturity:
  stage: COMPLETED
  implementation_status: production_runtime_with_phase1_bootstrap
  test_coverage: 100
  production_ready: true
semantic_parity:
  composite_score: 0.985
  gate_status: PASSED
  vectors:
    ast_parity: 0.99
    contract_parity: 0.98
    behavior_parity: 0.99
    handover_parity: 0.98
    doc_parity: 0.98
    supply_chain_parity: 0.99
autonomous_execution:
  orchestrator_agent: agent_sequential_plan_orchestrator
  execution_engine: dynamic_dag
  worktree_isolation: true
  max_healing_loops: 3
  handoff_protocol: hmac_sha256_attested
  anti_drift_gate: true
plan_dag:
  layer: 1
  predecessors:
  - plan_id: master_parent_framework
    consumes:
      capabilities: [CAP-03, CAP-08, CAP-16, CAP-36, IMPL-1.1, IMPL-1.2, IMPL-2.1, IMPL-3.1, IMPL-5.1]
      specs: [.nb/context/contracts/master_parent_framework_contract.yaml]
  successors: []
  emits:
    capabilities: [CAP-03, CAP-08, CAP-16, CAP-36, CAP-37, IMPL-1.1, IMPL-1.2, IMPL-2.1, IMPL-2.2, IMPL-3.1, IMPL-5.1, autonomous_agent_swarm_spawning_basic_tier_phase_1, basic_autonomous_ci_cd_self_repair_loop, embedded_free_tier_plugin_asset_integration_workflow_handoff_hooks_phase_2, embedded_free_tier_plugin_assets_startup_notification, git_hook_auto_installation_pre_commit_validation_phase_1, mandatory_rulesync_agent_rule_projection_local_zero_cost_free_tier, merkle_chain_blocking_validation_phase_1, registry_hook_multi_llm_settings_synchronizer_team_business_enterprise_only, sha_256_merkle_ledger_state_chaining, single_canonical_gatekeeper_binary, tree_sitter_ast_token_reduction]
    specs: [.nb/context/contracts/community_telemetry_schema.json, .nb/context/contracts/free_tier_capability_contract.yaml, .nb/context/rules/community_tier_isolation_invariants.md, .nb/context/rules/open_source_governance_rules.md]
---

# Parent Master Context Engineering Plan (Free Community Edition) — Detailed Implementation Guide

## 1. Executive Summary & Free Plan Scope

The **Percipience Parent Master Context Engineering Plan (Free Community Edition)** delivers a deterministic, tamper-evident, and token-efficient AI-driven software engineering framework. Tailored for individual developers, open-source maintainers, and community teams, this edition retains the essential core foundations:
- **Unified Agentic CI/CD Platform in `.nb/`**: The complete platform engine, gatekeeper CLI, configuration files, and test suites are housed inside `.nb/`, establishing a clean, self-contained Agentic CI/CD System independent of user project code.
- **Single Canonical Binary (`.nb/bin/percipience`)**: Eradication of all symlinks and redundant binaries; `.nb/bin/percipience` is the sole, cross-platform executable platform entry point.
- **Embedded Free Tier Assets in IntelliJ / PyCharm Plugin**: Complete binary, billing configurations, AST token pruning rules, and autonomous CI/CD workflow bundled directly into the plugin JAR resources for zero-dependency operation.
- **Interactive Workspace Startup Prompt**: On project open, newly created or uninitialized workspaces automatically prompt the developer with an interactive balloon notification to initialize the Free Community Tier.
- **Integrated IDE Execution Service**: Asynchronous CLI command execution (`gate`, `audit`, `cicd run`, `validate --layered`, `tokens summary`) directly inside JetBrains IDEs with real-time logging and VFS auto-refresh.
- **High-Efficiency Token Reduction**: 60%–80% context compression via AST skeletonization, attention budgeting, and static prefix pinning.
- **Cryptographic Merkle State Chain**: Continuous SHA-256 tamper-evident ledger tracking all artifact modifications, agent actions, and recovery snapshots.
- **Basic Autonomous CI/CD Setup**: Lightweight self-sustaining workspace hygiene, single-attempt bounded self-repair, contract verification, and automated Merkle state sealing.
- **Granular Sandbox Permissions for Local LLMs**: Scaffolding and granular cross-plugin sandbox permission control (`SandboxPermissionBroker`) for IDE-embedded LLMs.
- **Attested Multi-Agent Handover & Guaranteed Delivery Spooling**: Zero-drift attested tokens ($S_{SP} \ge 0.95$), persistent outbox/inbox delivery queues, single-use nonce replay defense, and topological cycle sentinel (`GAP-AGT-19`).
- **Essential Bootstrap Capabilities (IMPL-1.1, IMPL-1.2, IMPL-2.1, IMPL-5.1, IMPL-2.2, IMPL-4.1)**: Pre-commit git hook auto-installation (`IMPL-1.1`), pre-commit validator script (`IMPL-1.2`), agent swarm spawning (`IMPL-2.1`), Merkle chain blocking CI gate (`IMPL-5.1`), workflow hook registry synchronization (`IMPL-2.2`), and agent capability quota enforcement (`IMPL-4.1`).
- **Mandatory Rulesync Agent Rule Projection (`CAP-37` / `IMPL-3.1`, Free Tier Included)**: `.rulesync/` is the single canonical source of agent rules, commands, subagents, skills, MCP servers, model pins and permission policies, projected to every supported AI tool by `rulesync generate --targets "*" --features "*"`. Executes **after every heavy task** and **after context compression**, with a `--check` drift gate before the Merkle seal.

```mermaid
graph TD
  subgraph Free_Plan_Workspace["Free Plan Quad-Space Architecture"]
    UserSpace["user/<br/>(MVS Inputs, HITL Logs, Reports)"]
    WorkplaceSpace["workplace/<br/>(Project Code, Layered Modules, Portal)"]
    
    subgraph Agentic_CICD_Platform[".nb/ — Agentic CI/CD Platform System"]
      NBCli[".nb/bin/percipience<br/>(Sole Canonical Native Rust Gatekeeper CLI)"]
      NBConfig[".nb/config/<br/>(billing_plans, token_compression, byor)"]
      NBCore["Native Rust Engines (crates/*)<br/>(AST, Merkle, CI/CD, Parity, Packager)"]
      NBContext[".nb/context/<br/>(Contracts, Invariants, Merkle Ledger)"]
      NBAgentic[".nb/agentic/<br/>(Declarative Agents, Workflows, Prompts, Schemas)"]
      NBScripts[".nb/scripts/<br/>(Pre-commit & CI/CD Hooks)"]
      NBTests[".nb/tests/<br/>(Platform CI/CD Verification Suites)"]
    end
  end

  NBCli --> NBCore
  NBConfig --> NBCore
  NBCore --> NBContext
  NBAgentic --> NBCore
  NBScripts --> NBCli
  NBCli --> WorkplaceSpace
  UserSpace --> NBCli
  NBTests --> NBCore
```

---

## 2. Plan Tier Matrix & Boundary Ceilings

| Feature / Dimension | Free Community Plan (`plan_free`) | Team Plan (`plan_team`) | Business Plan (`plan_business`) | Enterprise Dedicated (`plan_enterprise`) |
| :--- | :--- | :--- | :--- | :--- |
| **Monthly Base Price** | **$0.00 / Free Forever** | $1,499 / mo | $4,499 / mo | $9,999 / mo |
| **Included Seats** | **1 Developer Seat** | 15 Seats | 50 Seats | Unlimited |
| **Concurrent Worktrees** | **1 Local Worktree** | 5 Worktrees | 20 Worktrees | Unlimited Distributed |
| **Monthly PR Audits** | **500 Audits / mo** | 5,000 Audits / mo | 25,000 Audits / mo | Unlimited |
| **AST Token Reduction** | **✅ Full (60%–80% savings)** | ✅ Full | ✅ Full | ✅ Full + Tree-Sitter Daemon |
| **Cryptographic Merkle Chain** | **✅ Local Linear SHA-256** | ✅ Local + Remote Sync | ✅ Local + Remote Sync | ✅ Multi-Region WORM S3/GCS |
| **Autonomous CI/CD** | **✅ Basic Setup (1-Retry Heal)** | ✅ Advanced (3-Retry) | ✅ Full Multi-Stage | ✅ Closed-Loop Swarm Triad |
| **Packaging & Obfuscation** | 🔒 Platform Core Encrypted (percipience readable) / User Plans Plaintext (Non-Encryptable) | 🔒 Platform Core Encrypted / User Plans Plaintext | ✅ `.nbpack` AES-256 (Platform & User Plans) | ✅ `.nbpack` RAM Enclave (Zero-Disk Plaintext) |
| **Basic Platform Tools Exposure** | ❌ Unexposed (No Plan to Expose Basic Tools) | ❌ Unexposed | ✅ Standard Tool Access | ✅ Full Unrestricted Platform SDK & Tool APIs |
| **Deployment Model** | **Local IDE & Git Worktree** | Cloud Shared Gateway | Cloud Shared Gateway | Dedicated Private VPC |
| **IDE Plugin Support** | **✅ IntelliJ & VSCode** | ✅ IntelliJ & VSCode | ✅ IntelliJ & VSCode | ✅ IntelliJ & VSCode + JCEF |
| **Startup Workspace Prompt** | **✅ Interactive Balloon Prompt** | ✅ Interactive + SSO | ✅ Interactive + SSO | ✅ Zero-Touch Managed Policy |
| **Sandbox Source Permissions** | **✅ Local Sandbox Broker** | ✅ Team RBAC | ✅ Enterprise RBAC | ✅ Zero-Trust Fine-Grained |

### 2.1 Encryption, Obfuscation & Tooling Exposure Boundaries for Free Tier

1. **Platform Core Infrastructure Encryption Invariant (`.nb/` & Master Plans)**:
   - All platform governance components — `.nb/context/` (wire contracts, non-overridable security invariants, Merkle state ledgers), `.nb/config/` (billing tiers, AST compression thresholds, BYOR configuration), `.nb/core/` (all 38 platform execution engines), and master engineering plans (including both the enterprise master plan and this Free Community Edition) — **stay encrypted, obfuscated, and cryptographically sealed**.
   - These platform assets are packaged within authenticated `.nbpack` / encrypted distribution envelopes and are **strictly readable and executable via the canonical `./.nb/bin/percipience` command** (and its companion JetBrains / PyCharm IDE execution service). Under no circumstance are internal platform engines, governance rules, or master plan assets exposed in unauthenticated or unencrypted formats.

2. **Free Tier User Plans Invariant (Strictly Plaintext & Non-Encryptable)**:
   - Custom layered plans, domain specifications, architecture blueprints, and prompts authored by Free Tier users within `workplace/` remain strictly **plaintext**.
   - Free Tier users are restricted from packaging, obfuscating, or encrypting their user plans. Free tier user plans are **non-encryptable**; `.nbpack` compilation, AES-256 envelope sealing, and in-memory RAM enclave execution are reserved exclusively for higher commercial tiers (`plan_business` and `plan_enterprise`).

3. **No Exposure of Basic Platform Tools to Free Tier Users**:
   - There is **no plan to expose basic platform tools** or internal developer utilities to Free Tier users.
   - Low-level compilation tools, raw packaging binaries (such as `percipience pack` or `NBPackEnvelope` compilers), AST rule modification tools, internal subagent toolkits, and raw cryptographic signing harnesses are **not exposed** to Free Tier users.
   - Free Tier users interact with the system strictly through standard high-level gatekeeper actions (`gate`, `audit`, `cicd run`, `validate --layered`, `tokens summary`) and the IntelliJ / PyCharm plugin UI. The underlying basic engineering tools remain sealed and unexposed.

---


## 2.2 Commercial Pricing Tier Packaging & Permissioning Pipeline

The platform uses `CommercialPackagerProvisioner` to package executables, scripts, core engines, contracts, and workflows according to the Commercial Pricing and Revenue model:

```mermaid
graph LR
    subgraph Packaging_Sources[".nb Source Assets"]
        S1[".nb/bin/percipience"]
        S2[".nb/config/"]
        S3[".nb/scripts/"]
        S4[".nb/core/ (Tier Filtered)"]
        S5[".nb/context/ (Contracts & Rules)"]
        S6[".nb/agentic/ (Free Agents & CI/CD)"]
    end

    subgraph Packaging_Engine["CommercialPackagerProvisioner (.nb/core)"]
        Pkg["package_tier(tier='plan_free')"]
        Lic["Generate Signed PERCIPIENCE_LICENSE.json"]
        Merkle["Seal Merkle State Block"]
    end

    subgraph Target_Provisioning["Provisioning Targets"]
        IJ["IntelliJ / PyCharm (src/main/resources/percipience/)"]
        VS["VSCode Extension (percipience_runtime/)"]
        Portal["SaaS Portal & Multi-Tenant Gateway (tenant_hierarchy.json)"]
    end

    Packaging_Sources --> Pkg
    Pkg --> Lic --> Merkle
    Merkle --> IJ
    Merkle --> VS
    Merkle --> Portal
```

### Free Tier Distribution Inclusions:
- **Executable**: `.nb/bin/percipience` with safe gatekeeper subcommands (`gate`, `audit`, `cicd run`, `validate --layered`, `tokens summary`, `terminal`, `context export`, `agent wrap`).
- **Core Engines**: 25 essential execution engines (AST optimizer, Merkle engine, token tracker, autonomous CI/CD, layered validator, error recovery, etc.). Raw package compiler tools (`NBPackEnvelope`, custom agent creators) are restricted.
- **Agentic**: Free specialist agents (`agent_psi_ast_bridge_specialist`, `agent_jetbrains_plugin_architect`, `agent_autonomous_healer`, `agent_merkle_ledger`, `agent_terminal_mode_specialist`, `agent_commercial_packager_provisioner`) and `basic_autonomous_cicd.yaml`.
- **License & Seal**: Cryptographically signed `PERCIPIENCE_LICENSE.json` with SHA-256 integrity digest and Merkle block audit trail.

---

## 3. Core Capability 1: High-Efficiency Token Reduction

The Free Plan incorporates platform token reduction to cut LLM inference costs and fit large codebases into constrained context windows.

### 3.1 JetBrains PSI & Structural AST Skeletonization
- **Mechanism**: Analyzes code files across Kotlin, Java, Python, TypeScript, JavaScript, and Go. It extracts class hierarchies, method signatures, return types, interfaces, and docstrings while stripping internal function execution bodies.
- **Compression Efficiency**: Delivers **60% to 80% reduction** in raw tokens.
- **Example**:
```python
# Raw Source Code (180 tokens)
def process_incoming_event(event_payload: dict, validate_signature: bool = True) -> EventResult:
    """Validates and routes incoming telemetry events."""
    if validate_signature:
        sig = event_payload.get("signature")
        if not verify_hmac(sig):
            raise InvalidSignatureError("HMAC verification failed")
    # ... 40 lines of internal event routing ...
    return EventResult(status="PROCESSED", event_id=event_payload["id"])

# AST-Pruned Context Streamed to LLM (32 tokens - 82% token savings)
def process_incoming_event(event_payload: dict, validate_signature: bool = True) -> EventResult:
    """Validates and routes incoming telemetry events."""
    ...
```

### 3.2 Context Attention Slicing & Proportional Budgeting
Ensures context windows do not suffer from middle-truncation or overflow:
- **15% Invariants & Security Contracts**: Top-level non-negotiable rules.
- **25% Interface & Wire Contracts**: Cross-module schemas (`.nb/context/contracts/`).
- **35% AST Symbol Skeletons**: Pruned codebase structure.
- **10% Memory & Agent Trajectories**: Recent execution steps.
- **15% Output Buffer**: Model response capacity.

### 3.3 Static Prefix Pinning for Prompt KV-Cache Optimization
All prompt templates place immutable instructions before dynamic payloads using standard delimiters (`<!-- STATIC_PREFIX_START -->` to `<!-- STATIC_PREFIX_END -->`), maximizing provider prompt cache reuse ($90\%$ cache hit discount).

---

## 4. Core Capability 2: Cryptographic Merkle State Chain

The Free Plan enforces zero-tamper auditability and state recovery through a deterministic SHA-256 Merkle DAG state ledger.

### 4.1 Merkle State Ledger Architecture
- **Ledger Path**: `.nb/context/ledger/context_ledger.yaml` (with sanitized public view `.nb/context/ledger/context_ledger.public.yaml`).
- **Block Equation**:
  $$\text{Block Hash}_i = \text{SHA-256}\left(\text{Block ID}_i \,\|\, \text{Prev Hash}_{i-1} \,\|\, \text{Merkle Root}_i \,\|\, \text{Git SHA} \,\|\, \text{Timestamp}\right)$$
- **State Integrity**: Every prompt execution, AST file modification, verification gate run, and healing attempt is sealed with a new block.

### 4.2 Recovery Points & Surgical Rollback
- **Recovery Point Identifiers**: `RP_GENESIS_000`, `RP_FREE_BOOTSTRAP_001`, `RP_AGENT_*`.
- **Zero-Residue Rollbacks**: If context contamination, hallucinated imports, or test failures exceed the retry boundary, the workspace is atomically rewound to the last verified recovery point.

---

## 5. Core Capability 3: Basic Autonomous CI/CD Setup & Hook Architecture

The Free Plan provides an out-of-the-box, lightweight autonomous CI/CD setup driven by `./.nb/bin/percipience` and configured in `.nb/agentic/custom/workflows/basic_autonomous_cicd.yaml` designed for single-seat local development and layered domain extension.

### 5.1 The 5-Step Continuous Workflow & Lifecycle Hooks
The pipeline topologically links platform engines and specialized agents through deterministic handoff hooks:
1. **Step 1: Self-Sustaining Hygiene (`platform.self_sustaining_engine`)**:
   - Reclaims expired ephemeral worktree locks (`.nb/workspaces/subagent_*`).
   - Cleans temporary scratch diffs and test artifacts (`user/scratch/`).
   - Verifies Merkle chain continuity ($100\%$ linear validity check).
   - *Handoff Hook*: `hook_hygiene_to_pruner` -> transfers `hygiene_clean_receipt`.
2. **Step 2: AST Token Reduction (`platform.ast_pruner`)**:
   - Analyzes project source directories using `.nb/config/token_compression_rules.yaml`.
   - Prunes ASTs to generate symbol skeletons for prompt context window optimization.
   - *Handoff Hook*: `hook_pruner_to_verifier` -> transfers `token_savings_receipt`.
3. **Step 3: Contract & Test Verification Gate (`platform.contract_verifier`)**:
   - Verifies wire contracts under `.nb/context/contracts/`.
   - Runs hermetic unit and integration tests under `workplace/modules/*/tests/`.
   - *Handoff Hook*: `hook_verifier_to_docs` -> transfers `test_and_contract_receipt`.
4. **Step 4: Living Documentation Synthesis (`agent_living_doc_architect`)**:
   - Synchronizes architectural markdown and Mermaid sequence diagrams in `workplace/docs/`.
   - Ensures AST symbol changes and schema revisions are documented without drift.
   - *Handoff Hook*: `hook_docs_to_merkle` -> transfers `workplace_docs_updated`.
5. **Step 5: Merkle State Commit & Seal (`platform.merkle_ledger`)**:
   - Appends verified block to `.nb/context/ledger/context_ledger.yaml`.
   - Anchors recovery point and updates public sanitized projection.

### 5.2 Git Hook Architecture & Automated Installation
- **Automated Hook Installer**: Located at `.nb/scripts/install_git_hook.sh` and invocable via `./.nb/bin/percipience hook install`.
- **Pre-Commit Hook**: Evaluates git staged status. If modifications are non-code/documentation-only, skips subagent execution; if source/contract deltas exist, triggers PR Gatekeeper verification.
- **Pre-Push Hook**: Runs full multi-stage contract, AST, and Merkle ledger integrity audit before remote transmission.

### 5.3 Layered Plan Agent Hook Integration & Reliable Spawning
To ensure subagents spawn reliably across complex workflows:
- **Multi-Tier Agent Registry**: The engine automatically discovers and indexes agent specifications across `.nb/agentic/custom/agents/`, `.nb/plan/agents/`, `.nb/plan/packages/*/agents/`, and `user/hitl/orphaned_context_files/agents/`.
- **Pre-Flight Contract Validation**: Prior to process spawning, input artifacts, schemas, and runtime dependencies are verified.
- **Isolated Ephemeral Sandboxes**: Subagents execute in dedicated workspace directories (`.nb/workspaces/subagent_<executor>/`), preventing concurrent file lock conflicts.
- **Supervised Bounded Retries**: Transient failures (e.g. process aborts or timeout errors) are automatically retried up to $N_{\max} = 3$ times with exponential backoff before escalating.

### 5.4 Intelligent Skippability Assessment & Verbose Output
Hooks incorporate a differential state evaluation engine:
- **Deterministic SHA-256 Fingerprinting**: Computes digests of all declared input files, contracts, and upstream receipts.
- **Persistent Ledger Receipt Cache**: Stored at `.nb/context/ledger/step_cache.json`.
- **Smart Skip Determination**: If input fingerprints match the cached receipt and output artifacts exist on disk, the step execution is skipped.
- **Verbose Reporting**: Emits structured console telemetry.

### 5.5 Guaranteed Handover Protocol, Anti-Drift Attestation & Cycle Prevention (`CAP-09`, `CAP-26`, `GAP-AGT-19`)
The Free Community Edition implements the exact same rigorous handover verification and delivery guarantees provided across enterprise tiers via `.nb/core/handoff_validator.py` and `.nb/agentic/schemas/handoff_schema.yaml`:

1. **Anti-Drift Attested Handoff Generation (`generate_attested_token`)**:
   - Prior to transferring context or triggering successor steps, the calling agent or platform engine MUST assert zero active drift by calculating $S_{SP}$ via `SemanticParityEngine.compute_parity_report()`.
   - If composite $S_{SP} < 0.95$, `generate_attested_token()` raises a hard error (`ValueError: Workspace exhibits active drift`), blocking token creation and forcing local code remediation or spec alignment.
   - The attested token cryptographically binds the SHA-256 hash of the payload artifact (`artifact_hash`), the anti-drift receipt hash (`parity_receipt_hash`), and a single-use random 128-bit cryptographic nonce into the HMAC-SHA256 signature.

2. **Persistent Two-Phase Outbox/Inbox Guaranteed Delivery**:
   - Passing payloads through `process_handover(payload, auto_dispatch=True)` validates the JSON Schema Draft-07 envelope and atomically spools the payload to `.nb/context/handoffs/outbox/` and recipient inbox `.nb/context/handoffs/inbox/{to_agent}/` with `delivery_status: DISPATCHED`.
   - The successor agent polls its local inbox via `poll_inbox(agent_id)`, verifies the artifact digest matches `artifact_hash`, and executes its sandboxed task.
   - Upon completion, the consumer invokes `acknowledge_handover(agent_id, handoff_id)`, which writes an `.ack` receipt and moves the envelope to `.nb/context/handoffs/archive/`.

3. **Replay Attack & Stale Resubmission Defense**:
   - The engine logs every processed token to `_SPENT_TOKENS`. Any attempt to replay a spent token or reuse a duplicate handoff ID is rejected with `REJECTED_REPLAYED_HANDOFF_TOKEN`.
   - If `ttl_seconds` is provided in the payload, the timestamp is verified against current UTC time; expired tokens trigger `REJECTED_EXPIRED_HANDOFF_TOKEN`.

4. **Swarm Graph Cycle Sentinel & Max-Hop Ceilings (`GAP-AGT-19`)**:
   - Payloads maintain an immutable `lineage: List[str]` and integer `hop_count`.
   - If `to_agent in lineage`, the handover is terminated with `REJECTED_CYCLE_OR_MAX_HOPS_EXCEEDED` to eliminate infinite recursive delegation deadlocks.
   - If `hop_count >= 5`, the handoff is rejected to prevent unmetered local token burn and process proliferation.

5. **Dynamic YAML Route Synchronization & Approved Agent Assertion**:
   - Valid routing edges are dynamically resolved from all active manifests in `.nb/agentic/workflows/*.yaml` (`load_dynamic_workflow_routes()`). Arbitrary open bypasses for custom workflows are strictly prohibited.
   - Target agents are verified against registered platform roles and `AgentPluginEngine` (`verify_agent_approval()`).

6. **Cryptographic Merkle State Ledger Sealing**:
   - Every confirmed handoff automatically seals an immutable Merkle block (`RP_HO_*`) into `context_ledger.yaml` via `MerkleEngine.seal_block()`.

### 5.6 Embedded Plugin Assets & Registry / Hook Synchronization Boundary

The Free Community tier ships its runtime inside the IntelliJ / PyCharm plugin distribution (`.nb/bundles/percipience-intellij-plugin-1.0.0.zip`) and operates strictly through the embedded gatekeeper CLI and plugin UI:
- **Bundled free-tier runtime** (`percipience/`): the canonical `bin/percipience` gatekeeper, `config/` (billing + token compression), the filtered `core/` engines, `agentic/custom/workflows/` (including `basic_autonomous_cicd.yaml`), and both parent master plan templates under `plan/`.
- **Free-tier workflow hooks**: the `basic_autonomous_cicd.yaml` pipeline links its steps via deterministic handoff hooks (`hook_hygiene_to_pruner`, `hook_pruner_to_verifier`, `hook_verifier_to_docs`, `hook_docs_to_merkle`).

The registry / workflow-hook synchronizer (`IMPL-2.2`, `.nb/core/agent_registry_synchronizer.py`) that reconciles `agent_registry`, `context_rules`, `context_contracts`, `workflow_registry`, and `workflow_hooks` into every LLM settings file (Claude Code, Gemini CLI, Aider, Cursor CLI) — and the sequential plan module orchestrator (`.nb/core/plan_module_orchestrator.py`) — are **Team / Business / Enterprise** capabilities and are **not** included in the Free Community tier bundle. The external rule projector described in §5.7 is a separate, local, zero-cost, MIT-licensed tool and **is** included in the Free Community tier.

### 5.7 Rulesync Unified Agent Rule Projection (`CAP-37`, `IMPL-3.1`) — Free Tier Included

The Free Community tier owns no registry service, but it still runs the same agents across the same IDEs and CLIs. `rulesync` closes that gap locally: a Node.js CLI (MIT, zero account, zero network calls during `generate`) that treats `.rulesync/` as the single canonical source of agent operating policy and projects it into every supported AI tool's native configuration files.

- **Canonical source**: `.rulesync/` — `rules/`, `mcp.json`, `models.json`, `commands/`, `subagents/`, `skills/`, `hooks/`, `permissions/`, `checks/`, `workflows/`, selected in `rulesync.jsonc`. Generated tool files are build artifacts and are never hand-edited.
- **Projection**: `rulesync generate --targets "*" --features "*"` renders all eleven features for every supported target — Claude Code, Codex CLI (`AGENTS.md`), GitHub Copilot, Cursor, Gemini CLI, OpenCode, Cline, Zed, JetBrains AI Assistant / Junie, Amp, Warp, Qwen Code, Kiro, and the shared `AGENTS.md` standard.
- **Deterministic and idempotent**: unchanged inputs never rewrite outputs, so the command is safe on every task and cheap inside a local hook.
- **Drift gate**: `rulesync generate --check --targets "*" --features "*"` exits `1` when any generated file is stale; `rulesync generate --dry-run` previews the write/delete plan and `rulesync doctor --strict` diagnoses the source tree read-only.

**Mandatory lifecycle placement (Free Community tier).** Rulesync runs twice per heavy-task cycle, and the second run is strictly ordered after context compression and before the Merkle seal:

```text
heavy task
  → context compression (CAP-03 / CAP-25: AST pruning, ConversationMemoryCompactor)
  → rulesync generate --targets "*" --features "*"        # post-compression projection
  → rulesync generate --check --targets "*" --features "*"  # drift gate, exit 1 on staleness
  → Merkle seal (post_merge_seal / hook_docs_to_merkle)
```

- **After every heavy task**: republish newly authored rules, commands, subagents, skills, model pins and permissions before handoff, so the next agent in any tool starts from current policy.
- **After context compression**: compression rewrites the canonical rule and plan projections; regenerating immediately afterwards is what prevents compressed rules from diverging across tools. Running rulesync *before* compression is a contract violation, because the compressed output would never be projected.
- **Drift is a gate failure**: `RULESYNC_PROJECTION_DRIFT` halts the sealing hook, reports the offending paths, and enters the bounded self-healing loop ($N \le 3$) before HITL quarantine. A missing runner is `RULESYNC_UNAVAILABLE` — never a silent skip.
- **Local toolchain**: `npx --yes rulesync@<pinned-version>`, the checksum-verified single binary, or the Homebrew tap. No paid service is required, so the Free Community tier keeps its $0 cost profile.

---

## 6. Quad-Space Partitioning for Free Plan

The workspace maintains strict separation across four distinct directories, distinguishing between the parent platform's Agentic CI/CD system (`.nb/`) and project-specific layered plan implementations (`workplace/`):

```text
nb_fairyfly/ (Workspace Root)
├── Cargo.toml                                # Rust Cargo Workspace definition
├── crates/                                   # Platform Crates (percipience-core, percipience-cli, percipience-orchestrator)
├── target/release/percipience                # Single static binary executable (< 15MB)
├── .nb/                                      # [PLATFORM AGENTIC CI/CD SYSTEM]
│   ├── bin/
│   │   └── percipience                       # Unified Agentic CI/CD CLI & Gatekeeper (Sole Executable)
│   ├── config/                               # Platform Configurations
│   ├── scripts/                              # Pre-commit & CI/CD Hooks
│   ├── tests/                                # Platform CI/CD Verification Suites
│   ├── plan/                                 # Governing Master Plans
│   ├── context/                              # Invariants, Contracts & Merkle Ledgers
│   └── agentic/                              # Local Agents & Autonomous Workflows
├── workplace/                                # [PROJECT-SPECIFIC LAYERED PLAN IMPLEMENTATIONS]
│   ├── modules/                              # Layered Domain Modules (IDE plugins, web portal)
│   ├── portal/                               # Project Web Portal backend
│   ├── src/                                  # Project Frontend
│   └── tests/                                # Project-Specific Tests
└── user/                                     # [USER / DEVELOPER ENCLAVE]
    ├── inputs/                               # Minimum Viable Set (MVS) specifications
    ├── hitl/                                 # Human-In-The-Loop logs & quarantines
    └── outputs/                              # Maturity reports & dashboard
```

---

## 7. IntelliJ Plugin: Bootstrapping, Embedded Binary, CLI Execution & Sandboxed LLM Permissions

The Percipience IntelliJ / PyCharm Plugin (`mod_intellij_plugin`) acts as the comprehensive IDE control plane for the Free Community Tier:

### 7.1 Bundled Free Tier Platform Assets in Plugin Distribution
The compiled plugin distribution (`.nb/bundles/percipience-intellij-plugin-1.0.0.zip`) directly packages the canonical platform binary, configurations, embedded engine schemas, and workflows inside its JAR resources (`percipience/`):
- `percipience/bin/percipience`: The full platform CLI single static binary (packaged with automatic Unix execution permissions `0755` applied on extraction).
- `percipience/embedded/`: Embedded engine assets and wire contracts via `rust-embed` for complete offline execution autonomy and zero-dependency environment hydration.
- `percipience/config/billing_plans.yaml`: Billing configuration enforcing the Free Community Tier (`plan_free`: 1 seat, 1 worktree, 500 PR audits/mo, AST token pruning, Merkle audit, basic autonomous CI/CD).
- `percipience/config/token_compression_rules.yaml`: AST pruning thresholds preserving function signatures while collapsing bodies.
- `percipience/workflows/basic_autonomous_cicd.yaml`: Ready-to-run 5-step autonomous CI/CD workflow.
- `percipience/plan/claude-context-engineering-parent-master-free_plan.md`: Free Tier master plan template.

### 7.2 Automated Workspace Detection & Interactive Startup Prompt
- **Startup Hook (`PercipienceProjectStartupActivity`)**: Implements JetBrains `com.intellij.openapi.startup.ProjectActivity`. When any project is opened, it evaluates `WorkspaceBootstrapper.isWorkspaceConfigured(basePath)`.
- **Interactive Balloon Notification**: If the workspace lacks `./percipience` (or `.nb/bin/percipience`), `.nb/config/billing_plans.yaml`, or `.nb/context/ledger/context_ledger.yaml`, it raises a non-intrusive interactive notification to initialize the Free Community Tier.
- **Action Handlers**: Unpacks bundled resources, scaffolds Quad-Space folders, and commits genesis Merkle block `RP_GENESIS_000`.

### 7.3 Asynchronous Execution Service (`PercipienceExecutionService`) & IDE Action Suite
The plugin registers a project-level service (`PercipienceExecutionService`) that enables developers to run CLI commands seamlessly within the IDE asynchronously on background threads with real-time stdout/stderr capture and VFS auto-refresh.

---

## 8. Capability Mapping (CAP-01 through CAP-37)

| ID | Foundational Capability | Free Community Tier Status | Platform Implementation Location |
| :--- | :--- | :--- | :--- |
| `CAP-01` | Multi-Format MVS Ingestion | Supported (Markdown & OpenAPI) | `crates/percipience-core/src/request_formalizer.rs` |
| `CAP-02` | Context Poisoning Detection & Rollback | Supported (Local Recovery Points) | `crates/percipience-security/src/poisoning_sentinel.rs`, `crates/percipience-orchestrator/src/surgical_rollback.rs` |
| `CAP-03` | Context Compression & GenAI Optimization | Supported (60%–80% AST Pruning) | `crates/percipience-core/src/ast_optimizer.rs`, `crates/percipience-core/src/token_optimizer_suite.rs` |
| `CAP-04` | Dynamic Multi-Model Cascading & Tiering | Supported (Local / BYO API Key) | `crates/percipience-orchestrator/src/cognitive_router.rs` |
| `CAP-05` | Git Worktree Workspace Isolation | Supported (Single Local Worktree) | `crates/percipience-orchestrator/src/worktree_engine.rs` |
| `CAP-06` | Automated Spec-to-Code Semantic Parity | Supported (AST Parity Verification) | `crates/percipience-core/src/living_doc_engine.rs` |
| `CAP-07` | Bounded TDD Self-Healing | Supported (1 Retry Auto-Repair) | `crates/percipience-orchestrator/src/error_recovery_orchestrator.rs` |
| `CAP-08` | Cryptographic Ledger Hash-Chain | Supported (SHA-256 `context_ledger.yaml`) | `crates/percipience-core/src/merkle_engine.rs` |
| `CAP-09` | Time-Travel Debugging & Visual DAG | Supported (Static HTML Dashboard) | `user/outputs/dashboard/index.html` |
| `CAP-10` | Context Maturity Evaluation Scorecard | Supported (Standard 6D Scorecard) | `crates/percipience-core/src/maturity_evaluator.rs` |
| `CAP-11` | Master Context Ledger & Commit Traceability | Supported (Full Traceability) | `.nb/context/ledger/context_ledger.yaml` |
| `CAP-12` | Universal Quad-Space Clean Bootstrapping | Supported (Automated in IDE Plugin) | `./percipience init` |
| `CAP-13` | Zero-Overhead Dual-Mode Architecture | Supported (Single & Multi-Module) | `./percipience` |
| `CAP-14` | Proprietary Obfuscation & `.nbpack` Enclaves | Platform Assets (`.nb/` & Master Plans) Stay Encrypted & Readable by `percipience`; User Plan Packaging Paid Tier Only | `crates/percipience-security/src/nbpack_envelope.rs` |
| `CAP-15` | External Issue Tracker & Jira MCP Server | Paid Tier Only (Team / Enterprise) | `.nb/config/issue_tracker_mcp.yaml` |
| `CAP-16` | Autonomous CI/CD Triad | Supported (`basic_autonomous_cicd.yaml`) | `crates/percipience-orchestrator/src/autonomous_cicd.rs` |
| `CAP-17` | Extensible Custom Agent Plugins | Supported (Local Custom Agents) | `crates/percipience-core/src/agent_plugin_engine.rs` |
| `CAP-18` | Production Token FinOps & Metering | Supported (Local Token Ledger) | `crates/percipience-core/src/token_tracker.rs` |
| `CAP-19` | Enterprise Observability Hub & Telemetry | Supported (Local Web Dashboard) | `crates/percipience-server/src/open_telemetry_exporter.rs` |
| `CAP-20` | 3-Tier Layered Context & BYOR | Supported (Local Git & SSH) | `crates/percipience-orchestrator/src/byor_adapter.rs`, `crates/percipience-core/src/layered_context_validator.rs` |
| `CAP-21` | Autonomous Living Documentation Engine | Supported (Markdown + Mermaid) | `crates/percipience-core/src/living_doc_engine.rs` |
| `CAP-22` | Distributed Redis Redlock Concurrency | Paid Tier Only (Enterprise) | `crates/percipience-orchestrator/src/worktree_engine.rs` |
| `CAP-23` | SEC 17a-4 / FINRA WORM Cloud Vault Egress | Paid Tier Only (Enterprise) | `crates/percipience-security/src/worm_egress.rs` |
| `CAP-24` | High-Throughput Tree-Sitter AST Daemon | Paid Tier Only (Enterprise) | `crates/percipience-core/src/native_tree_sitter_daemon.rs` |
| `CAP-25` | Multi-Dimensional 6D Token Compression Suite | Supported (AST + Doc + Config) | `crates/percipience-core/src/token_optimizer_suite.rs` |
| `CAP-26` | Multi-Dialect Diagnostic Log Slicing | Supported (Standard Traceback Slicer) | `crates/percipience-core/src/diagnostic_log_pruner.rs` |
| `CAP-27` | Declarative Quad-Space Runtime Boundary | Supported (Zero-Logic Facade) | `crates/percipience-core/src/runtime/` |
| `CAP-28` | Barrier Join Synchronization Engine | Supported (Local Step DAG) | `crates/percipience-orchestrator/src/workflow_orchestrator.rs` |
| `CAP-29` | 4-Pillar Error Taxonomy & Playbooks | Supported (Basic Healing Playbooks) | `crates/percipience-orchestrator/src/error_recovery_orchestrator.rs` |
| `CAP-30` | Cryptographic Prompt Manifest & Static Pinning | Supported (`prompt_manifest.yaml`) | `crates/percipience-core/src/prompt_drift_sentinel.rs`, `crates/percipience-core/src/prompt_prefix_pinning.rs` |
| `CAP-31` | Hierarchical Swarm Authority Tree | Supported (Local Agent Hierarchy) | `crates/percipience-security/src/swarm_governor.rs` |
| `CAP-32` | Adversarial Red-Team Fuzzing Engine | Supported (Standard Test Fuzzing) | `crates/percipience-security/src/adversarial_fuzzer.rs` |
| `CAP-33` | Proportional Attention Budgeting | Supported (15/25/35/10/15 Rule) | `crates/percipience-core/src/attention_budgeter.rs` |
| `CAP-34` | ReAct Trajectory Recording & Replay | Supported (`agentic/trajectories/`) | `crates/percipience-orchestrator/src/trajectory_recorder.rs` |
| `CAP-35` | Ambiguity Resolution & Clarification RFCs | Supported (`user/hitl/`) | `crates/percipience-core/src/ambiguity_resolver.rs` |
| `CAP-37` | Unified Agent Rule Projection & Mandatory Post-Task / Post-Compression Sync | Supported (Local `rulesync`, all targets) | `.rulesync/` → `rulesync generate --targets "*" --features "*"` (drift gate: `--check`) |
