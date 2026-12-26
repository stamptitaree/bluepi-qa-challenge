"""Dependency-free structural validation; does not run Robot or E2E browser."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
TEST = ROOT / "tests/todomvc.robot"
RESOURCE = ROOT / "resources/todo.resource"
LOCATORS = ROOT / "resources/locators.resource"

def section(text, name):
    marker = f"*** {name} ***"
    if marker not in text:
        raise AssertionError(f"Missing section: {marker}")
    return text.split(marker, 1)[1].split("*** ", 1)[0]

def main():
    cases = re.findall(r"^(TD\d{2}(?:-\d{2})? .+)$", section(TEST.read_text(encoding="utf-8"), "Test Cases"), re.M)
    assert len(cases) == 19, f"Expected 19 tests, got {len(cases)}"
    assert len(set(cases)) == 19, "Duplicate test names"
    groups = {case.split()[0].split("-")[0] for case in cases}
    assert groups == {f"TD{i:02d}" for i in range(1, 16)}, f"Scenario ID mismatch: {groups}"
    source = RESOURCE.read_text(encoding="utf-8")
    tests = TEST.read_text(encoding="utf-8")
    assert "Test Setup         Start Clean Todo Session" in tests
    assert "Test Teardown      End Todo Session" in tests
    assert "New Context" in source and "Close Browser" in source
    assert "Wait For Timeout" not in source + tests and "Sleep    " not in source + tests
    assert len(re.findall(r"^[A-Z][A-Za-z0-9 ]+$", section(source, "Keywords"), re.M)) >= 10
    locators = LOCATORS.read_text(encoding="utf-8")
    assert "${NEW_TODO}" in locators and "${TODO_ITEMS}" in locators
    assert (ROOT / ".github/workflows/qa.yml").is_file()
    assert (ROOT / "requirements.txt").is_file()
    assert (ROOT / "TEST_CASES.md").is_file()
    print("PASS: structural validation (19 cases, 15 scenario groups, setup and resources)")
    print("NOT RUN: Robot dry-run and live browser tests")

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"STATIC CHECK FAILED: {exc}", file=sys.stderr)
        sys.exit(1)
