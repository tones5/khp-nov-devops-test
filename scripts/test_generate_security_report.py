from generate_security_report import (
    summarize_gitleaks,
    summarize_semgrep,
    summarize_trivy,
)
import unittest


class TestSecurityReportSummarization(unittest.TestCase):

    def test_summarize_gitleaks_no_findings(self):
        data = {"findings": []}
        self.assertEqual(summarize_gitleaks(data), "No leaked secrets detected")

    def test_summarize_gitleaks_with_findings(self):
        data = {"findings": [{"rule": "secret1"}, {"rule": "secret2"}]}
        self.assertEqual(
            summarize_gitleaks(data), "2 leaked secret(s) found"
        )

    def test_summarize_semgrep_no_issues(self):
        data = {"results": []}
        self.assertEqual(summarize_semgrep(data), "No CRITICAL/HIGH issues found")

    def test_summarize_semgrep_with_issues(self):
        data = {
            "results": [
                {"extra": {"severity": "ERROR"}},
                {"extra": {"severity": "WARNING"}},
                {"extra": {"severity": "WARNING"}},
            ]
        }
        self.assertEqual(summarize_semgrep(data), "1 CRITICAL + 2 HIGH issue(s) found")

    def test_summarize_trivy_no_vulns(self):
        data = {"Results": []}
        self.assertEqual(summarize_trivy(data), "No CRITICAL/HIGH vulnerabilities")

    def test_summarize_trivy_with_vulns(self):
        data = {
            "Results": [
                {
                    "Vulnerabilities": [
                        {"Severity": "CRITICAL"},
                        {"Severity": "HIGH"},
                        {"Severity": "HIGH"},
                    ]
                }
            ]
        }
        self.assertEqual(summarize_trivy(data), "1 CRITICAL + 2 HIGH vulnerabilities")
