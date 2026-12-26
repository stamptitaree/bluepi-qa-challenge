# React TodoMVC Automation Test Design

**Target:** https://demo.playwright.dev/todomvc/#/  
**Precondition:** A fresh browser/context is created for each test; no Todos initially.  
**Execution status:** **NOT VERIFIED**. Test scripts require a real live run and CI validation.  
**Reference:** BluePi QA Challenge PDF, question 2, page 6.

| ID | Priority | Test steps | Expected results |
|---|---|---|---|
| TD01 | P0 | Add 3 tasks with Enter | Items appear in order; remaining 3; input reset |
| TD02-01 | P1 | Submit empty input | No task added |
| TD02-02 | P1 | Submit single space | No task added |
| TD02-03 | P1 | Submit 3 spaces | No task added |
| TD03-01 | P1 | Submit trimmed-value input | Leading and trailing spaces stripped |
| TD03-02 | P1 | Submit Thai text | Unicode content preserved |
| TD03-03 | P1 | Submit HTML-looking input | Rendered as literal text; no nested bold element |
| TD04 | P0 | Complete A, then reactivate | Checkbox and remaining count correct |
| TD05 | P0 | Double-click edit, submit Enter | Updated title persisted |
| TD06 | P1 | Double-click edit, submit Escape | Original title retained |
| TD07 | P1 | Edit a title to only spaces and Enter | Item removed; remaining adjusted |
| TD08 | P0 | Hover then click Destroy | Only selected item removed |
| TD09 | P0 | Filter Active/Completed/All | Correct subsets shown; remaining count correct |
| TD10 | P0 | Clear completed | Active item preserved; clear button hidden |
| TD11 | P1 | Toggle all twice | All completed then active; correct remaining count |
| TD12 | P0 | Reload with active and completed tasks | Both item titles and states persisted |
| TD13 | P1 | Add duplicate titles, toggle first | States remain independent |
| TD14 | P1 | Edit title, blur editor | New title saved |
| TD15 | P1 | Complete sole item, clear completed | Empty list; input remains usable |

Total: **19 executable test cases mapped to 15 scenario groups**. No actual `PASS` claimed until the suite runs.
