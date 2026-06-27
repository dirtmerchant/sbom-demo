.PHONY: sbom show-sbom diff-sbom show-aibom show-gap verify-attestation close-the-loop

# --- Part A: Traditional SBOM ----------------------------------------

sbom:
	@cyclonedx-py requirements requirements-lock.txt \
		--of JSON --sv 1.6 --output-reproducible \
		-o sbom/baseline.bom.json 2>/dev/null
	@/opt/homebrew/bin/cyclonedx validate \
		--input-file sbom/baseline.bom.json \
		--input-format json --fail-on-errors
	@echo ""
	@echo "  SBOM generated -> sbom/baseline.bom.json"

show-sbom:
	@echo ""
	@echo "  +----------------------------------------------+"
	@echo "  |         SBOM - CycloneDX v1.6 - VALID        |"
	@echo "  +----------------------------------------------+"
	@echo ""
	@jq -r '.components | sort_by(.name) | .[] | "    \(.name)@\(.version)"' \
		sbom/baseline.bom.json
	@echo ""
	@TOTAL=$$(jq '.components | length' sbom/baseline.bom.json); \
	echo "  -- $$TOTAL components --------------------------"
	@echo ""

diff-sbom:
	@echo ""
	@echo "  +----------------------------------------------+"
	@echo "  |        SBOM DIFF - baseline -> agent         |"
	@echo "  +----------------------------------------------+"
	@echo ""
	@jq -r '.components | sort_by(.name) | .[] | (.name + "@" + .version)' \
		sbom/baseline.bom.json > /tmp/sbom-baseline.txt
	@jq -r '.components | sort_by(.name) | .[] | (.name + "@" + .version)' \
		sbom/agent.bom.json > /tmp/sbom-agent.txt
	@echo "  Both BOMs: CycloneDX v1.6 -- VALID"
	@echo ""
	@BASELINE=$$(jq '.components | length' sbom/baseline.bom.json); \
	AGENT=$$(jq '.components | length' sbom/agent.bom.json); \
	echo "  baseline: $$BASELINE components"; \
	echo "  agent:    $$AGENT components"; \
	ADDED=$$((AGENT - BASELINE)); \
	echo "  added:    +$$ADDED"
	@echo ""
	@echo "  -- New dependencies (no human reviewed these) -"
	@echo ""
	@diff /tmp/sbom-baseline.txt /tmp/sbom-agent.txt \
		| grep '^>' | sed 's/^> /    + /'
	@echo ""
	@echo "  -- Green. Valid. Nobody signed off on this. ----"
	@echo ""

# --- Part B: AIBOM + Attestation ------------------------------------

show-aibom:
	@echo ""
	@echo "  +----------------------------------------------+"
	@echo "  |     AIBOM - CycloneDX v1.6 - AI Model BOM   |"
	@echo "  +----------------------------------------------+"
	@echo ""
	@echo "  Model:"
	@jq -r '.components[0] | "    name:     \(.name)\n    version:  \(.version)\n    purl:     \(.purl)\n    type:     \(.type)"' \
		aibom/agent.aibom.json
	@echo ""
	@echo "  Model Architecture:"
	@jq -r '.components[0].modelCard.modelParameters | "    task:     \(.task)\n    arch:     \(.modelArchitecture)"' \
		aibom/agent.aibom.json
	@echo ""
	@echo "  Training Data:"
	@jq -r '.components[0].modelCard.modelParameters.datasets[] | "    [\(.type)] \(.name) -> \(.contents.url)"' \
		aibom/agent.aibom.json
	@echo ""
	@echo "  License:"
	@jq -r '.components[0].licenses[0].license.id // "unknown"' \
		aibom/agent.aibom.json | sed 's/^/    /'
	@echo ""
	@SCORE=$$(jq -r '.properties[] | select(.name=="aibom:completeness:score") | .value' \
		aibom/agent.aibom.json); \
	echo "  -- Completeness Score: $$SCORE / 100 -----------"
	@echo ""
	@echo "  Fields the SBOM could never hold:"
	@echo "    [x] model lineage + architecture"
	@echo "    [x] training data provenance"
	@echo "    [x] weight identifier (commit hash)"
	@echo "    [x] model card considerations"
	@echo ""

show-gap:
	@echo ""
	@echo "  +----------------------------------------------+"
	@echo "  |    THE GAP - What the AIBOM doesn't hold     |"
	@echo "  +----------------------------------------------+"
	@echo ""
	@echo "  Searching agent.aibom.json for agent decision..."
	@echo ""
	@printf "  Who added pandas?             "; \
	if jq -e '.. | strings | select(test("agent|claude|who added|decision"))' \
		aibom/agent.aibom.json >/dev/null 2>&1; \
	then echo "FOUND"; else echo "NOT FOUND"; fi
	@printf "  What prompt drove the change? "; \
	if jq -e '.. | strings | select(test("prompt|instruction|request"))' \
		aibom/agent.aibom.json >/dev/null 2>&1; \
	then echo "FOUND"; else echo "NOT FOUND"; fi
	@printf "  Which tool calls were made?   "; \
	if jq -e '.. | strings | select(test("tool.call|edit.*requirements|pip install"))' \
		aibom/agent.aibom.json >/dev/null 2>&1; \
	then echo "FOUND"; else echo "NOT FOUND"; fi
	@printf "  What commit introduced it?    "; \
	if jq -e '.. | strings | select(test("cdba72f|agent-build|requirements\\.txt.*pandas"))' \
		aibom/agent.aibom.json >/dev/null 2>&1; \
	then echo "FOUND"; else echo "NOT FOUND"; fi
	@echo ""
	@echo "  The AIBOM inventories the model."
	@echo "  It says nothing about who decided to add pandas."
	@echo ""
	@echo "  -- Richer BOM. Same blind spot. ---------------"
	@echo ""

verify-attestation:
	@echo ""
	@echo "  +----------------------------------------------+"
	@echo "  |   ATTESTATION - cosign verify-blob           |"
	@echo "  +----------------------------------------------+"
	@echo ""
	@cosign verify-blob \
		--key cosign.pub \
		--bundle attestation/agent-action.bundle \
		attestation/agent-action.intoto.jsonl 2>&1
	@echo ""
	@echo "  Attested decision:"
	@echo ""
	@jq -r '.predicate | "  agent:   \(.agent)\n  model:   \(.model)\n  prompt:  \(.prompt)\n  action:  \(.tool_calls[1].action)\n  commit:  \(.resulting_commit)"' \
		attestation/agent-action.intoto.jsonl
	@echo ""
	@echo "  -- VERIFIED: signed agent action ---------------"
	@echo ""

close-the-loop:
	@echo ""
	@echo "  ================================================"
	@echo "           CLOSING THE LOOP"
	@echo "  ================================================"
	@echo ""
	@echo "  -- THE PROBLEM --------------------------------"
	@echo ""
	@jq -r '.components | sort_by(.name) | .[] | (.name + "@" + .version)' \
		sbom/baseline.bom.json > /tmp/sbom-baseline.txt
	@jq -r '.components | sort_by(.name) | .[] | (.name + "@" + .version)' \
		sbom/agent.bom.json > /tmp/sbom-agent.txt
	@diff /tmp/sbom-baseline.txt /tmp/sbom-agent.txt \
		| grep '^>' | sed 's/^> /    + /'
	@echo ""
	@echo "  6 dependencies. Valid SBOM. No human chose them."
	@echo ""
	@echo "  -- THE ANSWER ---------------------------------"
	@echo ""
	@cosign verify-blob \
		--key cosign.pub \
		--bundle attestation/agent-action.bundle \
		attestation/agent-action.intoto.jsonl 2>&1
	@echo ""
	@jq -r '.predicate | "  agent:   \(.agent)\n  model:   \(.model)\n  prompt:  \(.prompt)\n  action:  \(.tool_calls[1].action)\n  commit:  \(.resulting_commit)"' \
		attestation/agent-action.intoto.jsonl
	@echo ""
	@echo "  Same change. Now attested."
	@echo ""
	@echo "  -- Nobody signed off on this -- but now"
	@echo "     something can. -----------------------------"
	@echo ""
