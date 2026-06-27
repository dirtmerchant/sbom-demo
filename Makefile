.PHONY: sbom show-sbom diff-sbom show-aibom show-gap verify-attestation close-the-loop

# ─── Part A: Traditional SBOM ────────────────────────────────────

sbom:
	@cyclonedx-py requirements requirements-lock.txt \
		--of JSON --sv 1.6 --output-reproducible \
		-o sbom/baseline.bom.json 2>/dev/null
	@/opt/homebrew/bin/cyclonedx validate \
		--input-file sbom/baseline.bom.json \
		--input-format json --fail-on-errors
	@echo ""
	@echo "  SBOM generated → sbom/baseline.bom.json"

show-sbom:
	@echo ""
	@echo "  ┌──────────────────────────────────────────────┐"
	@echo "  │         SBOM · CycloneDX v1.6 · VALID        │"
	@echo "  └──────────────────────────────────────────────┘"
	@echo ""
	@jq -r '.components | sort_by(.name) | .[] | "    \(.name)@\(.version)"' \
		sbom/baseline.bom.json
	@echo ""
	@TOTAL=$$(jq '.components | length' sbom/baseline.bom.json); \
	echo "  ── $$TOTAL components ──────────────────────────"
	@echo ""

diff-sbom:
	@echo ""
	@echo "  ┌──────────────────────────────────────────────┐"
	@echo "  │        SBOM DIFF · baseline → agent          │"
	@echo "  └──────────────────────────────────────────────┘"
	@echo ""
	@jq -r '.components | sort_by(.name) | .[] | (.name + "@" + .version)' \
		sbom/baseline.bom.json > /tmp/sbom-baseline.txt
	@jq -r '.components | sort_by(.name) | .[] | (.name + "@" + .version)' \
		sbom/agent.bom.json > /tmp/sbom-agent.txt
	@echo "  Both BOMs: CycloneDX v1.6 — VALID"
	@echo ""
	@BASELINE=$$(jq '.components | length' sbom/baseline.bom.json); \
	AGENT=$$(jq '.components | length' sbom/agent.bom.json); \
	echo "  baseline: $$BASELINE components"; \
	echo "  agent:    $$AGENT components"; \
	ADDED=$$((AGENT - BASELINE)); \
	echo "  added:    +$$ADDED"
	@echo ""
	@echo "  ── New dependencies (no human reviewed these) ─"
	@echo ""
	@diff /tmp/sbom-baseline.txt /tmp/sbom-agent.txt \
		| grep '^>' | sed 's/^> /    + /'
	@echo ""
	@echo "  ── Green. Valid. Nobody signed off on this. ────"
	@echo ""
