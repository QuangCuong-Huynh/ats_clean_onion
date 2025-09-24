#!/usr/bin/env bash
set -e

echo "[*] Initializing professional project management folders..."

# Root project folder
mkdir -p project

# ----------------------------------
# Docs
# ----------------------------------
mkdir -p project/docs/{architecture,adr,requirements,user-guides,developer-guides}
echo "# Docs" > project/docs/README.md

# ----------------------------------
# Business Analysis
# ----------------------------------
mkdir -p project/ba/{workflows,use-cases,personas,backlog}
echo "# Business Analysis" > project/ba/README.md

# ----------------------------------
# QA (Quality Assurance)
# ----------------------------------
mkdir -p project/qa/{checklists,automation,standards}
echo "# Quality Assurance" > project/qa/README.md
touch project/qa/strategy.md

# ----------------------------------
# QC (Quality Control)
# ----------------------------------
mkdir -p project/qc/{reports,evidence,traceability}
echo "# Quality Control" > project/qc/README.md

# ----------------------------------
# Reports
# ----------------------------------
mkdir -p project/reports/{metrics,compliance,audits}
echo "# Reports" > project/reports/README.md

# ----------------------------------
# GRC (Governance, Risk, Compliance)
# ----------------------------------
mkdir -p project/grc/{policies,risk-register,compliance-matrix,audits,incidents}
echo "# Governance, Risk & Compliance" > project/grc/README.md

# ----------------------------------
# Templates
# ----------------------------------
mkdir -p project/templates/{adr,qa,qc,ba,docs,reports,grc}
echo "# Templates" > project/templates/README.md

# Add starter templates
cat > project/templates/adr/adr-template.md <<EOL
# ADR-XXXX: [Title]
- Status: [Proposed | Accepted | Deprecated]
- Date: YYYY-MM-DD
- Context: Why is this decision needed?
- Decision: What choice has been made?
- Consequences: What trade-offs result?
EOL

cat > project/templates/qa/test-case-template.md <<EOL
# Test Case ID: QA-TC-001
## Title: [Feature/Scenario]
### Preconditions:
- System setup
### Steps:
1. Step one
2. Step two
### Expected Result:
- [What should happen]
### Actual Result:
- [To be filled after execution]
### Status: [Pass/Fail]
EOL

cat > project/templates/grc/risk-register-template.md <<EOL
# Risk Register

| ID | Risk Description | Likelihood | Impact | Mitigation | Owner |
|----|------------------|------------|--------|------------|-------|
| R-001 | Unauthorized DB access | Medium | High | IAM + RBAC | Security Team |
EOL

# ----------------------------------
# Done
# ----------------------------------
echo "[*] Project folders initialized successfully!"
