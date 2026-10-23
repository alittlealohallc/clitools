# mvrepo Enhancement Analysis Report

**Date:** 2026-08-17  
**Subject:** Integration of Naming Convention Validation into mvrepo Script  
**Reviewer:** Senior Developer  
**Status:** Recommendations & Sample Implementations Provided

---

## Executive Summary

Adding naming convention validation to `mvrepo` is a **high-value enhancement** that prevents naming chaos and reduces operational friction. However, the current naming conventions document has several edge cases and ambiguities that will require clarification before deployment.

**Real-life Impact:**
- ✅ **Advantages:** Enforces consistent repo naming across teams, prevents naming conflicts, simplifies auditing, catches errors before they propagate to remote
- ❌ **Disadvantages:** Adds validation latency, requires schema maintenance, strict rules may feel restrictive for internal/experimental projects, adds complexity to batch operations (CSV mode)

---

## Language Recommendations

### Best Two Choices:

#### 1. **Python (RECOMMENDED PRIMARY)**
- **Why:** Better regex + validation library ecosystem (`re`, `pathspec`, `pydantic`)
- **File I/O:** Native, fast directory traversal (`os.walk`, `pathlib`)
- **Remote parsing:** Native TOML/JSON parsing for `wrangler.toml/package.json` verification
- **Schema validation:** Can leverage `pydantic` for declarative rule enforcement
- **Error messages:** Superior formatting and suggestion generation
- **Cross-platform:** zsh-free, works on macOS/Linux/WSL identically
- **Executable:** Smaller runtime overhead than Node for CLI tool

**Trade-off:** Requires Python 3.8+; might not be installed on minimal systems.

#### 2. **Node.js (RECOMMENDED SECONDARY)**
- **Why:** Fast, modern async I/O, JSON-native (better for remote URL parsing)
- **Libraries:** `zod` for schema validation, `chalk` for colored output
- **Regex:** Full ES2024 support, lookbehinds, named captures
- **Directory scan:** `fs.promises` + `glob` is performant
- **Portability:** Already required by `node/` tools in repo
- **Bundling:** Can generate single-file executable with `pkg`

**Trade-off:** Slower startup time for validation-only passes; larger script file.

### Why NOT Zsh (Current):
- Limited regex (no named captures, lookbehind, lookahead without GNU tools)
- Slow for large directory traversals (no async I/O)
- String manipulation requires Perl fallback (defeats "single language" goal)
- Error message generation is verbose and error-prone

---

## Naming Convention Analysis: Flaws & Design Issues

### ✅ Strengths
1. **Clear prefaceId taxonomy** — well-defined use cases
2. **Hyphen-delimited segments** — easy to parse programmatically
3. **Case rules (lowercase)** — eliminates ambiguity
4. **Examples cover most cases**

### ⚠️ Identified Flaws & Gaps

#### Flaw 1: Ambiguous `clientId` for Internal Projects
**Issue:** Pattern says `clientId` for internal projects defaults to `alittlealohallc`, but doesn't clarify:
- What if organization changes? (hardcoded org name is fragile)
- What if user has multiple orgs? (no org routing)

**Recommendation:**
- Amend to: clientId (internal): Use --org flag, defaults to env var DEFAULT_ORG or "alittlealohallc"
- Example: client-utahfiber-landing (external) tools-alittlealohallc-skills (internal, default org) tools-another-org-skills (internal, custom org)

---

#### Flaw 2: No Segment Length Validation
**Issue:** "3–20 chars" is mentioned for `clientId` and `appId`, but:
- No minimum length for `prefaceId` (is `c-x-y` allowed?)
- Total repo name length unchecked (GitHub has 100-char limit for some operations)
- No guidance on multi-word handling (should `my-cool-app` be `mycoolapp`?)

**Recommendation:**
- Add explicit limits:
    - prefaceId: 4–8 chars (fixed enum: client, tools, template, apps, study, docs)
    - clientId: 3–20 chars
    - appId: 5–20 chars
    - Total name: ≤ 100 chars
- Rationale: Keeps names readable; client-utahfiber-landing (27 chars) is near upper bound for a realistic 3-segment name.

---

#### Flaw 3: No Collision Detection Rules
**Issue:** Convention says "Must not duplicate the `prefaceId`" but:
- What about collisions across orgs? (`client-utahfiber-landing` vs. `client-acmecorp-landing` both valid but unique)
- What about case-folding? (mvrepo converts to lowercase; existing `Client-UtahFiber-Landing` would collide)
- Folder name vs. remote name mismatch: If local folder is `client-utahfiber-landing` but remote is `client-utahfiber-Landing`, which wins?

**Recommendation:**
- Add explicit collision rules:
    - All names must be globally unique across ~/git (case-insensitive)
    - If user tries to rename old-name → new-name and new-name already exists locally (case-insensitive), reject with suggestions
    - GitHub/GitLab remote name must match local folder name (after lower-hyphen-case conversion)

---

#### Flaw 4: No Guidance on Renaming Into Convention
**Issue:** mvrepo's core job is renaming, but:
- What if a repo was created before naming convention existed? (e.g., `MyAwesomeApp` → what should it become?)
- Should mvrepo validate that the OLD name follows convention? (Yes/no policy unclear)
- What if `--org` differs from current origin? (Should it auto-update the path?)

**Recommendation:**
- Clarify mvrepo behavior:
    - Do NOT require old_name to follow convention (it's likely non-compliant)
    - DO require new_name to follow convention (enforce forward consistency)
    - If --org differs from current origin owner, automatically update path accordingly
    - If new_name would move project to different provider (e.g., github → gitlab), require explicit --dest confirmation

---

#### Flaw 5: Project Folder Structure Circular Reference
**Issue:** Says "see tier-*.md for exact tree" but:
- No fallback if tier files are unavailable
- No guidance on what to do if folder structure doesn't match tier expectation
- Unclear if renaming should preserve folder structure or reorganize to match tier

**Recommendation:**
- Simplify: mvrepo should ONLY rename and move the root folder. It should NOT reorganize internal structure. That's a separate concern (scaffold/init tool).

---

## Detailed Flaw Comparison Table

| Issue | Severity | Current State | Recommendation |
|-------|----------|---------------|-----------------|
| Ambiguous internal org naming | Medium | `alittlealohallc` hardcoded | Make org configurable via `--org` flag + env var |
| No total name length limit | Low | Unchecked | Add 100-char max (GitHub API limit) |
| No collision detection rules | High | Vague | Require global uniqueness (case-insensitive) |
| Case-folding collisions | High | Not addressed | Reject if lowercase(new) ∈ lowercase(existing) |
| Old name validation unclear | Medium | No policy | Only validate new_name; old_name can be any string |
| Renaming across providers | Medium | Allowed but risky | Require explicit `--dest` if changing provider |
| Tier structure link is circular | Low | Vague reference | Don't validate folder structure in mvrepo |

---

## Recommended Script Features (Python & Node.js)

Both sample implementations should:

1. **Load naming rules** from a data file (`naming-rules.json`):
   ```json
   {
     "prefaceIds": ["client", "tools", "template", "apps", "study", "docs"],
     "segments": {
       "prefaceId": { "minLen": 4, "maxLen": 8 },
       "clientId": { "minLen": 3, "maxLen": 20 },
       "appId": { "minLen": 5, "maxLen": 20 }
     },
     "totalMaxLen": 100,
     "forbiddenPatterns": ["^.*-.*-.*-.*$"]  // Reject 4+ segments
   }

2. **Scan all repos** (~/git, ~/git/github, ~/git/gitlab):
    - Collect all existing folder names (case-insensitive index)
    - Collect all remote URLs and extract owner/repo names
    - Build index: { "lowercase-name": { folder: path, remotes: [urls] } }

3. **Validate new_name**:
    - Parse into segments: client-utahfiber-landing → ["client", "utahfiber", "landing"]
    - Check: prefaceId in enum, lengths within bounds, no forbidden patterns
    - Check: no collision with existing folders (case-insensitive)
    - If old_name already renamed (folder doesn't match old_name), warn user

4. **Suggest alternatives**:
    - If validation fails, auto-generate 3 suggestions by:
    - Tweaking appId (shorten, simplify)
    - Tweaking clientId (abbreviate)
    - Incrementing suffix (e.g., landing-2, landing-v2)
    - Verify each suggestion against rules and existing names

5. **Interactive mode**:
    - Show validation error
    - Offer suggestions
    - Prompt: "Use suggestion 1? (y/n) / Enter custom name? / Show existing repos? / Exit?"
    - Loop until valid

---

## Sample Implementation: Python

See `naming-validator.py` and `naming-rules.json` (below).

### Key features:

- Uses `pathlib` for cross-platform directory handling
- `pydantic` for declarative schema validation (can be swapped for `jsonschema`)
- Colored output via ANSI codes (no external dependency)
- Supports dry-run mode (default) before actual changes

---

## Sample Implementation: Node.js

See `naming-validator.js` and `naming-rules.json` (same as Python version).

### Key features:

- Async I/O for fast directory scan
- `zod` for schema validation (TypeScript-optional)
- Colored output via `chalk`
- Can be bundled into single executable via `pkg`

---

## Integration Path

1. **Phase 1**: Deploy Python version as new `tools/` command: `mvrepo-validate`

    - Standalone validation tool, doesn't modify repo
    - Gathers user feedback on UX
    - Tests collision detection in real repos

2. **Phase 2**: Integrate validation into `shell/mvrepo.zsh` as pre-flight check

    - Call Python validator before any git operations
    - Respect user choices (accept, modify, or exit)

3. Phase 3: (Optional) Rewrite full `mvrepo` in Python/Node if UX proves solid

    - Better performance for batch operations (CSV mode)
    - Unified error handling and logging

---

## Appendix: Unresolved Questions for Product Owner

1. **Organization flexibility**: Should --org be optional, or required for clarity?
2. **Batch collision handling**: If CSV file has duplicate new_names, how should script behave? (Fail fast / Warn / Generate unique suffixes?)
3. **Existing non-compliant repos**: Should `mvrepo` have a `--strict` flag to enforce convention retroactively?
4. **Case preservation**: Should mvrepo reject names with uppercase, or auto-convert? (Current: auto-converts; convention seems strict.)


## Decisions

Thank you for the clear report. Below are answers to questions and recommendations. Assume nothing. Ask questions for clarification. Review and implement if no clarification needed.

- language: python (3.14.7 installed)

- flaw 1: notes:
  - I need a script updated before I can implement as a env.ENTRY
  - for now, use "aloha" as default until I get the script updated
  - you can also add commented out code to implement when I have that ready

- flaw 2: new rules:
  - all fields have 3-20 chars, mostly free-form
  - `prefaceId`: fixed enum, not free-form
  - remove any special chars, (-) included
  - allow an optional fourth `projectId` field at the end of the `new_name`, free-form, 3-20 chars, totalMaxLen: 100

- flaw 3: notes:
  - follow recommendation, with notes below:
    - second bullet: 
      - if `new_name` is the same as folder name (case-insensitive) but repo name is not the same:
        - warn user then make the changes to the folder (lowercase) and repo (change)
      - if `new_name` is the same as folder and repo name (case-insensitive):
        - warn user with suggestions (include suggestion to make `new_name` lowercase if not already)
    - on mismatch: lowercase wins

- flaw 4: follow recommendation

- flaw 5: follow recommendation

- recommended script features - notes:
  1. reject 5+ segments (allow optional `projectId` as 4th)
  2. Build index: { "lowercase-name": { **name: "case-sensitive-name",** folder: path, remotes: [urls] } }
    - preserves case of existing folder name for "flaw 3" warn suggestions
  4. more options:
    - if match is only case-insensitive, warn user and change to lowercase
    - suggest to add a `-projectId` or version `-v#` to `new_name`
  5. Prompt to include "show existing folders" or index keys and values from 2.

- Unresolved questions:
  1. default right now to "aloha" and add commented out code to read env.DEFAULT_ORG (or similar)
  2. same as "Recommended Script Features" #4
  3. no, only validate `new_name` against conventions
  4. warn user then auto-convert
