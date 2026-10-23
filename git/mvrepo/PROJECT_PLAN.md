# PROJECT_PLAN.md

## Context & Objectives

**Task:** Enhance mvrepo script with naming convention validation (Phase 1 complete, Phase 2 in progress).

**Current State:**
- Phase 1: Standalone Python validator (`mvrepo-v2-phase1.py`) operational
- 6/7 core tests passing; logging not capturing to file
- Multiple UX/display issues identified for Phase 2

**Next Goal:** 
- Complete Phase 2 fixes (display, collision logic, logging)
- Prepare Phase 3 integration plan into `mvrepo.zsh`

---

## Key Artifacts

### Configuration
- **naming-rules.json**: Validation rules (prefaceIds, segment lengths, patterns)
  - Location: `~/git/clitools/git/mvrepo/naming-rules.json`
  - Key change: `appId` minLen changed from 5 to 3

### Scripts
- **mvrepo-v2-phase1.py**: Phase 1 (complete, 6/7 tests pass)
- **mvrepo-v3-phase1.py**: Phase 1 with bug fixes (logging, display)
- **mvrepo-v3-phase2.py**: Phase 2 (logging, collision logic, interactive mode stubs)

### Documentation
- **PHASE2.md**: Action items and validation steps for next session

---

## Critical Issues to Fix (Phase 2)

### Display/Output Issues
1. **Collision message duplication** — Message printed twice (once to logger, once to stdout)
2. **Symbol display** — Use `[VALID]`/`[ERROR]`/`[WARN]` instead of UTF-8 checkmarks
3. **Path abbreviation** — Convert `/Users/ne0crank/...` to `~/...`
4. **Table wordwrap** — Multi-line remote URLs; collapse to single line per remote
5. **Option key labels** — Change `(y)` to `(l)` for "lowercase", `(n)` to `(x)` for "exit"

### Logic Issues
1. **Invalid suggestions** — When names are identical (same case), don't suggest lowercase as option
2. **Logging to file** — `~/.mvrepo/validator-YYYY-MM-DD.log` not being created/written
3. **Collision detection** — Check if old_name matches existing folder to distinguish case mismatch from true collision

### Phase 2 Requirements
- [ ] Fix logger: write to file + console separately
- [ ] Simplify collision output: one message, one flow
- [ ] Fix suggestion logic: no "lowercase" option if already lowercase
- [ ] Better case detection: old_name vs new_name vs existing
- [ ] Abbreviate paths: `~/` instead of `/Users/ne0crank/`
- [ ] Standardize symbols: color + text labels
- [ ] Stub interactive mode: prepare structure for Phase 3

---

## Testing Checklist Summary

| Test | Status | Issue |
|------|--------|-------|
| T1: Valid name | ✓ Pass | — |
| T2: Invalid name (1 segment) | ✓ Pass | — |
| T3: Invalid name (1 segment) | ✓ Pass | — |
| T4: Collision detection | ✗ Fail | Duplicate message; invalid suggestions |
| T5: Show repos (filter) | ✓ Pass | Wordwrap in paths/remotes |
| T6a: CSV all valid | ✓ Pass | — |
| T6b: CSV with failure | ✓ Pass | — |
| T7: Log file creation | ✗ Fail | No log file written |

---

## Phase 1 Notes (from user testing)

### Raw Results Summary
- **minLen for appId updated:** 5 → 3 (affects validation)
- **Test 4 failure:** Duplicate collision output; suggestions include invalid option (lowercase when already lowercase)
- **Test 7 failure:** Log file not created in `~/.mvrepo/`
- **Display issues:** Paths not shortened; symbols not color-coded consistently; table wraps

### User Requests (Phase 2)
1. Replace UTF-8 symbols with colored text labels (`[VALID]`, `[ERROR]`, `[WARN]`)
2. Abbreviate paths: `/Users/ne0crank/` → `~/`
3. Format tables without wordwrap; multi-line remotes OK
4. Change option labels: `(y)` → `(l)`, `(n)` → `(x)`
5. Fix collision logic: don't suggest lowercase if already lowercase
6. Create/write log files properly
7. Remove duplicate messages; consolidate output

---

## File Locations

```
~/git/clitools/git/mvrepo/
 ├── naming-rules.json # Config (no changes needed)
 ├── mvrepo-v2-phase1.py # Original Phase 1 (has bugs)
 ├── mvrepo-v3-phase1.py # Phase 1 fixed (new) 
 ├── mvrepo-v3-phase2.py # Phase 2 (new) 
 ├── PHASE2.md # Next steps & checks (new) 
 └── mvrepo.zsh # Main script (not yet integrated)

~/.mvrepo/
 └── validator-YYYY-MM-DD.log # To be created/written (Phase 2 fix)
```

---

## Dependencies

- Python 3.14.7+
- No external libraries (stdlib only)
- Git (for remote inspection)

---

## Phase 3 Preview (Not in this session)

- Integrate validator into `mvrepo.zsh`
- Add interactive mode (accept user input, re-validate)
- Implement batch atomic transactions (rollback on error)
- Add remote URL sync validation
- Support `--org` flag + env var

---

## Session Continuity Notes

To resume in next session:
1. Load this document
2. Review PHASE2.md (action items)
3. Apply user's responses to PHASE2 checklist
4. Implement mvrepo-v3-phase2.py updates
5. Run full test suite with new version
6. Record results for Phase 3 integration plan

---

**Last Updated:** 2026-08-18  
**Phase:** 2 In Progress  
**Token Budget:** ~200K (this session used ~150K; reserve 50K for next)