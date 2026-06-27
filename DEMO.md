# DEMO.md — Operator Script

**Talk:** "Nobody Signed Off on This: From SBOM to AIBOM in the Age of Agentic Coding" (BSides Cache County)

**Setup:** All outputs are pre-generated and committed. Nothing requires network at demo time. Run `make <target>` from the `sbom-demo/` directory on the `agent-build` branch.

**Agent action captured:** 2026-06-27 from a real Claude Code session. Replayed, not live.

---

## Deck values (fill from demo output)

| Chip | Value |
|------|-------|
| Baseline component count | **18** |
| Agent component count | **24** |
| Agent diff | **+6 dependencies** |
| AIBOM completeness score | **63.4 / 100** |
| verify-attestation result | **Verified OK** |

---

## Clip 1 — Section 1: "The SBOM is mature and trustworthy"

**Command:**
```
make show-sbom
```

**Expected output:**
```
  +----------------------------------------------+
  |         SBOM - CycloneDX v1.6 - VALID        |
  +----------------------------------------------+

    PyYAML@6.0.3
    annotated-types@0.7.0
    anyio@4.14.1
    click@8.4.2
    fastapi@0.115.12
    h11@0.16.0
    httptools@0.8.0
    idna@3.18
    pydantic@2.11.7
    pydantic_core@2.33.2
    python-dotenv@1.2.2
    starlette@0.46.2
    typing-inspection@0.4.2
    typing_extensions@4.15.0
    uvicorn@0.34.3
    uvloop@0.22.1
    watchfiles@1.2.0
    websockets@16.0

  -- 18 components --------------------------
```

**Money line:** "18 components — CycloneDX v1.6 — VALID"

**Voiceover lands on:** This is a real, conformant SBOM. It tells you exactly what's in this build. The tooling is mature, standardized, and it works.

---

## Clip 2 — Section 2: "The SBOM stayed green while an agent changed the build"

**Command:**
```
make diff-sbom
```

**Expected output:**
```
  +----------------------------------------------+
  |        SBOM DIFF - baseline -> agent         |
  +----------------------------------------------+

  Both BOMs: CycloneDX v1.6 -- VALID

  baseline: 18 components
  agent:    24 components
  added:    +6

  -- New dependencies (no human reviewed these) -

    + numpy@2.5.0
    + pandas@2.2.3
    + python-dateutil@2.9.0.post0
    + pytz@2026.2
    + six@1.17.0
    + tzdata@2026.2

  -- Green. Valid. Nobody signed off on this. ----
```

**Money line:** "Green. Valid. Nobody signed off on this."

**Voiceover lands on:** An agent was asked to add a feature. It chose pandas — a 15MB data-science library — to format a text string. Six new transitive deps. Both SBOMs validate. The SBOM faithfully recorded a choice no human made.

---

## Clip 3 — Section 5: "The AIBOM frontier — what it gets right"

**Command:**
```
make show-aibom
```

**Expected output:**
```
  +----------------------------------------------+
  |     AIBOM - CycloneDX v1.6 - AI Model BOM   |
  +----------------------------------------------+

  Model:
    name:     bert-base-uncased
    version:  86b5e093
    purl:     pkg:huggingface/google-bert/bert-base-uncased@86b5e093
    type:     machine-learning-model

  Model Architecture:
    task:     fill-mask
    arch:     bert

  Training Data:
    [dataset] bookcorpus -> https://huggingface.co/datasets/bookcorpus
    [dataset] wikipedia -> https://huggingface.co/datasets/wikipedia

  License:
    Apache-2.0

  -- Completeness Score: 63.4 / 100 -----------

  Fields the SBOM could never hold:
    [x] model lineage + architecture
    [x] training data provenance
    [x] weight identifier (commit hash)
    [x] model card considerations
```

**Money line:** "Completeness Score: 63.4 / 100 — Fields the SBOM could never hold"

**Voiceover lands on:** This is the bleeding edge. The AIBOM captures model lineage, training data, weight hashes — fields the traditional SBOM structurally cannot hold. Real tool, real output, productized today.

**Tier:** Productized today (OWASP AIBOM Generator)

---

## Clip 4 — Section 5→6: "The gap the AIBOM still leaves"

**Command:**
```
make show-gap
```

**Expected output:**
```
  +----------------------------------------------+
  |    THE GAP - What the AIBOM doesn't hold     |
  +----------------------------------------------+

  Searching agent.aibom.json for agent decision...

  Who added pandas?             NOT FOUND
  What prompt drove the change? NOT FOUND
  Which tool calls were made?   NOT FOUND
  What commit introduced it?    NOT FOUND

  The AIBOM inventories the model.
  It says nothing about who decided to add pandas.

  -- Richer BOM. Same blind spot. ---------------
```

**Money line:** "Richer BOM. Same blind spot."

**Voiceover lands on:** The AIBOM inventories the model beautifully. But it has no field for "an agent decided to add pandas." The decision itself — the autonomous action — is invisible to every BOM format we have.

---

## Clip 5 — Section 6: "Closing the gap with attestation"

**Command:**
```
make verify-attestation
```

**Expected output:**
```
  +----------------------------------------------+
  |   ATTESTATION - cosign verify-blob           |
  +----------------------------------------------+

Verified OK

  Attested decision:

  agent:   claude-code
  model:   claude-sonnet-4-20250514
  prompt:  Add a styled quote endpoint that formats quotes with metadata
  action:  added pandas==2.2.3
  commit:  cdba72f

  -- VERIFIED: signed agent action ---------------
```

**Money line:** "Verified OK — agent: claude-code, action: added pandas==2.2.3"

**Voiceover lands on:** This is assemble-it-yourself — not turnkey, not productized. A real cosign signature over a real agent action. Local key here; keyless against Fulcio in production. But the point: the decision is now a signed, verifiable artifact.

**Tier:** Assemble-it-yourself today (cosign + in-toto predicate, hand-wired)

---

## Clip 6 — Section 6: "The callback — same change, inverted outcome"

**Command:**
```
make close-the-loop
```

**Expected output:**
```
  ================================================
           CLOSING THE LOOP
  ================================================

  -- THE PROBLEM --------------------------------

    + numpy@2.5.0
    + pandas@2.2.3
    + python-dateutil@2.9.0.post0
    + pytz@2026.2
    + six@1.17.0
    + tzdata@2026.2

  6 dependencies. Valid SBOM. No human chose them.

  -- THE ANSWER ---------------------------------

Verified OK

  agent:   claude-code
  model:   claude-sonnet-4-20250514
  prompt:  Add a styled quote endpoint that formats quotes with metadata
  action:  added pandas==2.2.3
  commit:  cdba72f

  Same change. Now attested.

  -- Nobody signed off on this -- but now
     something can. -----------------------------
```

**Money line:** "Nobody signed off on this — but now something can."

**Voiceover lands on:** Same diff. Same six dependencies. First time we saw them, they were invisible decisions in a valid SBOM. Now: who did it (claude-code), what model (claude-sonnet-4), what prompt, what action, what commit — signed and verified. The gap isn't closed by a richer BOM. It's closed by attesting the agent action itself.

**Callback structure:** Opening (diff-sbom) showed a component nobody decided on. Closing (verify-attestation) shows who-or-what decided it. Same structure, inverted outcome.

---

## Tiering summary (visual on screen)

| Tier | Target | What it shows |
|------|--------|---------------|
| **Productized today** | `show-aibom` | Real OWASP tool, real completeness score |
| **Assemble-it-yourself today** | `verify-attestation` | Real cosign sig, hand-wired in-toto predicate |
| **Where it's heading** | *(narration only)* | Automated agent-action capture in CI, keyless signing, policy engines consuming attestations |

---

## Speculative / "where it's heading" talking points (narration only, no code)

- CI/CD pipelines that automatically capture agent actions as attestations alongside SBOMs
- Keyless signing via Sigstore/Fulcio — no key management, transparency log provides audit trail
- Policy engines (e.g., Kyverno, OPA) that gate deployment on both SBOM completeness AND agent-action attestation
- CycloneDX or SPDX future spec revisions with first-class fields for "autonomous decision provenance"
- Agent harness standards that emit structured action logs in a common schema
