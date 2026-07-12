# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Demonstration repository for the talk "Nobody Signed Off on This: From SBOM to AIBOM in the Age of Agentic Coding" (BSides Cache County). It illustrates the gap between what SBOMs capture vs. autonomous agent decisions, and shows how attestation closes that gap.

The repo contains a FastAPI service where an AI agent added a `/quote/styled` endpoint using pandas for simple text formatting — intentionally overengineered to demonstrate the narrative. All demo artifacts (SBOMs, AIBOM, attestation bundles) are pre-generated and committed.

## Commands

### Run the application

```bash
pip install -r requirements-lock.txt
uvicorn app.main:app --reload
```

### Demo targets (all offline, no network required)

```bash
make show-sbom           # Display baseline SBOM (18 components)
make diff-sbom           # Diff baseline vs agent SBOM (shows +6 new deps)
make show-aibom          # Display AIBOM with ML metadata
make show-gap            # Show AIBOM is silent on agent decision
make verify-attestation  # Verify cosign signature over agent action
make close-the-loop      # Full narrative: unapproved deps → signed attestation
```

### SBOM validation

```bash
/opt/homebrew/bin/cyclonedx validate --input-file sbom/baseline.bom.json --input-format json
```

## Architecture

**Branch structure matters:** `main` has the baseline 18-dependency service; `agent-build` (current) has the agent-modified version with 24 dependencies, AIBOM, and signed attestation.

### Application (`app/`)

- `main.py` — FastAPI app with three endpoints: `/health`, `/quote`, `/quote/styled`
- `model_config.py` — HuggingFace model identity config (google-bert/bert-base-uncased)

### Pre-generated artifacts

- `sbom/baseline.bom.json` — CycloneDX v1.6 SBOM from baseline (18 components)
- `sbom/agent.bom.json` — CycloneDX v1.6 SBOM after agent changes (24 components)
- `aibom/agent.aibom.json` — OWASP AIBOM with ML model metadata (63.4/100 completeness)
- `attestation/agent-action.json` — Structured record of agent's tool calls, prompt, and deps added
- `attestation/agent-action.intoto.jsonl` — in-toto predicate wrapping the action record
- `attestation/agent-action.bundle` — cosign signature bundle

### Signing

- `cosign.pub` — Public verification key (committed)
- `cosign.key` — Private signing key (gitignored, demo-only)

### Toolchain

- **CycloneDX Python** for SBOM generation from `requirements-lock.txt`
- **OWASP AIBOM Generator** for ML model BOMs
- **cosign** + **in-toto** predicates for attestation signing/verification
- **jq** used extensively in Makefile for JSON manipulation

## Key context

- This is a **talk artifact**, not a production application. There are no tests, linting, or CI pipelines.
- The Makefile (172 lines) is the primary demo driver — it uses `jq`, `diff`, `cosign`, and `cyclonedx` CLI tools.
- Dependencies are managed via `requirements.txt` (4 direct) and `requirements-lock.txt` (24 total, fully pinned).
- The 6-commit history on `agent-build` tells a deliberate story; commit order and messages are part of the demo narrative.
