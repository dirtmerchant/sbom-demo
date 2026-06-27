# sbom-demo

Demo repo for **"Nobody Signed Off on This: From SBOM to AIBOM in the Age of Agentic Coding"** (BSides Cache County).

## What this demonstrates

A traditional SBOM faithfully records *what's* in a build but is structurally blind to *who or what decided* it should be there. The AIBOM frontier captures far more — model lineage, weights, training data — and is **still** blind to the agent's autonomous decision. The only thing that closes the gap is attestation of the agent action itself.

## Branches

- **`main`** — Baseline FastAPI service with 18 pinned dependencies
- **`agent-build`** — Agent-added feature with pandas (24 deps), AIBOM, and signed attestation

## Make targets

```
make show-sbom           # Part A: show baseline SBOM components
make diff-sbom           # Part A: diff baseline vs agent SBOM
make show-aibom          # Part B: show AIBOM with ML-specific fields
make show-gap            # Part B: prove AIBOM is silent on agent decision
make verify-attestation  # Part B: verify signed agent action
make close-the-loop      # Part B: the callback — problem then answer
```

All targets run offline. No network required.

## Operator script

See [DEMO.md](DEMO.md) for the full per-clip operator script with expected output, money lines, and voiceover guidance.

## Signing

The cosign keypair is **throwaway / demo-only**. The private key (`cosign.key`) is gitignored. The public key (`cosign.pub`) is committed for verification. In production, use keyless signing against Fulcio.

## Tools used

- [CycloneDX Python](https://github.com/CycloneDX/cyclonedx-python) — SBOM generation
- [CycloneDX CLI](https://github.com/CycloneDX/cyclonedx-cli) — SBOM validation
- [OWASP AIBOM Generator](https://github.com/GenAI-Security-Project/aibom-generator) — AIBOM generation + completeness scoring
- [cosign](https://github.com/sigstore/cosign) — attestation signing and verification
- [in-toto](https://in-toto.io/) — attestation predicate format
