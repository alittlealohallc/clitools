# MVREPO NEXT PHASE

## Next Phase

Phase 2 cleanup and validation

Goal: Complete the remaining Phase 2 fixes, verify the behavior, and produce a reliable base for Phase 3 integration.

## Step 1: Fix Duplicate Console Output

Status: NEXT TASK

Choose and apply one output model.

Recommended model:

- Logger writes diagnostic and user-facing messages to the log file.
- `validate()` returns a structured result or message.
- `main()` prints the user-facing result exactly once.
- The console logger should not also write validation results to stdout.

Required checks:

- [ ] Valid names appear once
- [ ] Invalid names appear once
- [ ] Collision messages appear once
- [ ] CSV row results appear once
- [ ] Repository-index startup information appears once
- [ ] Log files continue receiving all required entries

Expected result:

```bash
[INFO] Repository index built: 29 repos found
[VALID] Name valid: client-utahfiber-landing
```

There should not be a second copy of the validation result.

## Step 2: Re-run Phase 1 Tests

Status: NOT STARTED AFTER DUPLICATE-OUTPUT FIX

Run:

```bash
python3 mvrepo-v3-phase1.py -n client-utahfiber-landing
echo $?

python3 mvrepo-v3-phase1.py -n invalid_name
echo $?

python3 mvrepo-v3-phase1.py -n test
echo $?

python3 mvrepo-v3-phase1.py -n client-purplepenguin-www
echo $?

python3 mvrepo-v3-phase1.py --show-repos
echo $?

python3 mvrepo-v3-phase1.py -f test-repos.csv
echo $?
```

Verify:

- [ ] Test 1 returns exit code `0`
- [ ] Test 2 returns exit code `1`
- [ ] Test 3 returns exit code `1`
- [ ] Test 4 returns exit code `2`
- [ ] Test 5 returns exit code `0`
- [ ] Test 6a returns the documented success code
- [ ] Test 6b returns the documented batch-failure code
- [ ] Every result is displayed once
- [ ] Suggestions are valid
- [ ] Option labels are `c`, `s`, and `x`

## Step 3: Verify Logging

Status: CONFIRMED, RECHECK AFTER CODE CHANGES

Run:

```bash
ls -la ~/.mvrepo/
tail -100 ~/.mvrepo/validator-$(date +%Y-%m-%d).log
```

Verify:

- [ ] The log is still created under `~/.mvrepo/`
- [ ]  The log is not created only in the current directory
- [ ]  Log entries contain timestamps
- [ ]  DEBUG entries are present
- [ ]  INFO entries are present
- [ ]  ERROR entries are present
- [ ]  Console color escape codes are not unnecessarily stored in log messages
- [ ]  Each validation event is logged once

Potential follow-up:

The current historical log contains ANSI escape sequences. Decide whether logs should contain plain text only. Plain-text logs are generally easier to search and process.

## Step 4: Verify Repository Display

Status: PARTIALLY COMPLETE

Run:

```bash
python3 mvrepo-v3-phase1.py --show-repos
python3 mvrepo-v3-phase1.py --show-repos --filter client
```

Verify:

- [ ] Paths use `~/` where applicable
- [ ] Long paths do not overwrite the next column
- [ ] Remote URLs are displayed without Python list syntax
- [ ] Multiple remotes use separate lines when necessary
- [ ] `(none)` is shown for repositories without remotes
- [ ] `--filter client` actually filters the displayed rows
- [ ] Header and separator widths match the selected column widths

## Step 5: Verify Collision and Case Handling

Status: NOT COMPLETE

Use an existing repository such as:

```bash
python3 mvrepo-v3-phase2.py -n test-case-folder
```

Verify:

- [ ] A case-only difference is distinguished from a different-name collision
- [ ] The lowercase option appears only when it is a meaningful choice
- [ ] The old name is considered correctly
- [ ] The existing folder name is displayed with its original case

## Step 6: Verify Organization Resolution

Status: NOT COMPLETE

Run:

```bash
export DEFAULT_ORG="custom-org"
python3 mvrepo-v3-phase2.py -n client-utahfiber-landing
unset DEFAULT_ORG
```

Verify:

- [ ] `DEFAULT_ORG` is read when no `--org` argument is supplied
- [ ] `--org` overrides `DEFAULT_ORG`
- [ ] The default value is used when neither is supplied
- [ ] The resolved organization is logged or otherwise observable if required

## Step 7: Verify Interactive Flag Behavior

Status: STUB ONLY

Run:

```bash
python3 mvrepo-v3-phase2.py \
  -n client-purplepenguin-www \
  --interactive
```

For the current Phase 2 version, verify only:

- [ ] The flag is accepted
- [ ] The script does not crash
- [ ] The collision result is still returned
- [ ] No incomplete prompt loop is presented as working functionality

Do not mark interactive mode complete until user input, revalidation, and exit behavior are implemented.

## Step 8: Correct the Documentation

Status: REQUIRED

Update `PHASE2.md` and related notes so they:

- [ ] Do not claim duplicate output is fixed until it is actually fixed
- [ ] State that logs are stored in `~/.mvrepo/`
- [ ] Distinguish expected output from actual output
- [ ] Use the verified exit codes
- [ ] Record the result of Tests 8 through 10
- [ ] Avoid emojis and emoticons
- [ ] Use plain text status labels such as `PASS`, `FAIL`, `PARTIAL`, and `NOT STARTED`

## Completion Criteria for This Phase

Phase 2 cleanup is complete when:

- [ ] All Phase 1 tests have been rerun
- [ ] Validation and collision output is not duplicated
- [ ] Logging still works
- [ ] Repository display is readable
- [ ] Collision and case handling are verified
- [ ] Organization resolution is verified
- [ ] Interactive mode is clearly documented as a stub
- [ ] Documentation matches actual behavior

After these checks pass, begin Phase 3 with interactive input handling and integration into `mvrepo.zsh`.