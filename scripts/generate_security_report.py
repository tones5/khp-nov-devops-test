#!/usr/bin/env python3
import json
import os
import sys

REPORTS_DIR = sys.argv[1] if len(sys.argv) > 1 else "reports"


def summarize_gitleaks(data):
    if not data:
        return "No leaked secrets detected"
    findings = data if isinstance(data, list) else data.get("findings", [])
    count = len(findings)
    return (
        f"{count} leaked secret(s) found"
        if count > 0
        else "No leaked secrets detected"
    )


def summarize_semgrep(data):
    results = data.get("results", [])
    critical = sum(1 for r in results if r.get("extra", {}).get("severity") == "ERROR")
    high = sum(1 for r in results if r.get("extra", {}).get("severity") == "WARNING")
    if critical + high == 0:
        return "No CRITICAL/HIGH issues found"
    return f"{critical} CRITICAL + {high} HIGH issue(s) found"


def summarize_trivy(data):
    vulns = []
    for result in data.get("Results", []):
        vulns.extend(result.get("Vulnerabilities", []))
    critical = sum(1 for v in vulns if v.get("Severity") == "CRITICAL")
    high = sum(1 for v in vulns if v.get("Severity") == "HIGH")
    if critical + high == 0:
        return "No CRITICAL/HIGH vulnerabilities"
    return f"{critical} CRITICAL + {high} HIGH vulnerabilities"


def load_report(tool_name):
    """Load JSON file from the tool's artifact folder"""
    # handle missing file gracefully
    if os.path.exists(f"{REPORTS_DIR}/{tool_name}.json"):
        try:
            with open(f"{REPORTS_DIR}/{tool_name}.json", "r", encoding="utf-8") as f:
                return json.load(f)
        except json.JSONDecodeError:
            raise ValueError(f"Invalid JSON format in {tool_name} report.")
    else:
        raise FileNotFoundError(f"Report file for {tool_name} not found.")


def main():
    try:
        gitleaks_data = load_report("gitleaks")
        report_gitleaks = summarize_gitleaks(gitleaks_data)
    except (FileNotFoundError, ValueError) as e:
        report_gitleaks = f"Failed to load: {str(e)}"

    try:
        semgrep_data = load_report("semgrep")
        report_semgrep = summarize_semgrep(semgrep_data)
    except (FileNotFoundError, ValueError) as e:
        report_semgrep = f"Failed to load: {str(e)}"

    try:
        trivy_data = load_report("trivy")
        report_trivy = summarize_trivy(trivy_data)
    except (FileNotFoundError, ValueError) as e:
        report_trivy = f"Failed to load: {str(e)}"

    markdown = f"""
# Security Scan Summary

### Gitleaks - Secrets Detection
{report_gitleaks}

### Semgrep - Code & SCA
{report_semgrep}

### Trivy - Image Vulnerabilities
{report_trivy}

**Deployed image:** `{os.getenv('IMAGE_TAG', 'unknown')}`
**Commit:** `{os.getenv('GITHUB_SHA', 'unknown')}`
"""

    print(markdown)

    summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary_path:
        with open(summary_path, "a", encoding="utf-8") as f:
            f.write(markdown + "\n\n")


if __name__ == "__main__":
    main()
