# Phase 1 notes

## initial notes

- I renamed script to: `mvrepo-v2-phase1.py`

---

## Raw Results

### Checklist Test 1

```
> python mvrepo-v2-phase1.py -n client-utahfiber-landing
[INFO] Building repository index...
[INFO] Repository index built: 29 repos found
[INFO] Validating new_name='client-utahfiber-landing', old_name='None'
[INFO] ✓ Name valid: client-utahfiber-landing
✓ Name valid: client-utahfiber-landing
```

#### Test 1 Exit Code: 0
#### Test 1 Script Logic: Pass

---

### Checklist Test 2

```
> python mvrepo-v2-phase1.py -n invalid_name            
[INFO] Building repository index...
[INFO] Repository index built: 29 repos found
[INFO] Validating new_name='invalid_name', old_name='None'
[ERROR] ✗ Parse error: Name must have 3-4 segments, got 1
✗ Parse error: Name must have 3-4 segments, got 1
```

#### Test 2 Exit Code: 1
#### Test 2 Script Logic: Pass

---

### Checklist Test 3

```
> python mvrepo-v2-phase1.py -n test        
[INFO] Building repository index...
[INFO] Repository index built: 29 repos found
[INFO] Validating new_name='test', old_name='None'
[ERROR] ✗ Parse error: Name must have 3-4 segments, got 1
✗ Parse error: Name must have 3-4 segments, got 1
```

#### Test 3 Exit Code: 1
#### Test 3 Script Logic: Pass

---

### Checklist Test 4 

```
> python mvrepo-v2-phase1.py -n client-purplepenguin-www                      
[INFO] Building repository index...
[INFO] Repository index built: 29 repos found
[INFO] Validating new_name='client-purplepenguin-www', old_name='None'
[WARNING] ✗ Collision detected!
  Existing name (case): client-purplepenguin-www
  Folder: /Users/ne0crank/git/github/client-purplepenguin-www
  Remotes: ['https://github.com/kentknowsme/purplepenguin-pro.git', 'https://github.com/kentknowsme/purplepenguin-pro.git']

Suggestions:
  1. client-purplepenguin-www-v2
  2. client-purplepenguin-www-v3
  3. client-purplepenguin-www-alt

Options:
  - Choose suggestion (1-3)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (n)

✗ Collision detected!
  Existing name (case): client-purplepenguin-www
  Folder: /Users/ne0crank/git/github/client-purplepenguin-www
  Remotes: ['https://github.com/kentknowsme/purplepenguin-pro.git', 'https://github.com/kentknowsme/purplepenguin-pro.git']

Suggestions:
  1. client-purplepenguin-www-v2
  2. client-purplepenguin-www-v3
  3. client-purplepenguin-www-alt

Options:
  - Choose suggestion (1-3)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (n)
```

#### Test 4 Exit Code: 2
#### Test 4 Script Logic: Fail: exact duplicate "collision detected" warnings

### Checklist Test 5

```
> python mvrepo-v2-phase1.py --show-repos --filter client
[INFO] Building repository index...
[INFO] Repository index built: 29 repos found

Indexed Repositories:

Folder Name                    Path                                               Remotes                                 
------------------------------------------------------------------------------------------------------------------------
aiprompts                      /Users/ne0crank/git/github/aiprompts               https://github.com/TweekFawkes/prompts.git, https://github.com/TweekFawkes/prompts.git
alittlealoha-pro               /Users/ne0crank/git/alittlealoha-pro               https://github.com/kentknowsme/alittlealoha-pro.git, https://github.com/kentknowsme/alittlealoha-pro.git
alittlealoha-prvdocs           /Users/ne0crank/git/gitlab/alittlealoha-prvdocs    (none)                                  
app-alittlealoha-pro           /Users/ne0crank/git/app-alittlealoha-pro           https://github.com/alittlealohallc/app-alittlealoha-pro, https://github.com/alittlealohallc/app-alittlealoha-pro
apps-alittlealohallc-www       /Users/ne0crank/git/github/apps-alittlealohallc-www https://github.com/alittlealohallc/apps-alittlealohallc-www.git, https://github.com/alittlealohallc/apps-alittlealohallc-www.git
blog-kentknowsme-com           /Users/ne0crank/git/github/blog-kentknowsme-com    https://github.com/kentknowsme/blog-kentknowsme-com.git, https://github.com/kentknowsme/blog-kentknowsme-com.git
bsides-lilygo-passport         /Users/ne0crank/git/github/bsides-lilygo-passport  https://github.com/alittlealoha/bsides-lilygo-passport.git, https://github.com/alittlealoha/bsides-lilygo-passport.git
BSidesSLC26                    /Users/ne0crank/git/github/BSidesSLC26             https://github.com/Atlantium-AI/BSidesSLC26, https://github.com/Atlantium-AI/BSidesSLC26
claude_pilled                  /Users/ne0crank/git/github/claude_pilled           https://github.com/TweekFawkes/claude_pilled.git, https://github.com/TweekFawkes/claude_pilled.git
client-purplepenguin-www       /Users/ne0crank/git/github/client-purplepenguin-www https://github.com/kentknowsme/purplepenguin-pro.git, https://github.com/kentknowsme/purplepenguin-pro.git
clitools                       /Users/ne0crank/git/clitools                       https://github.com/alittlealohallc/clitools.git, https://github.com/alittlealohallc/clitools.git
dev-kentknowsme-com            /Users/ne0crank/git/dev-kentknowsme-com            https://github.com/kentknowsme/dev-kentknowsme-com.git, https://github.com/kentknowsme/dev-kentknowsme-com.git
docs-alittlealoha-pro          /Users/ne0crank/git/docs-alittlealoha-pro          https://github.com/alittlealoha/docs-alittlealoha-pro.git, https://github.com/alittlealoha/docs-alittlealoha-pro.git
docs-kentknowsme-com           /Users/ne0crank/git/docs-kentknowsme-com           https://github.com/kentknowsme/docs-kentknowsme-com, https://github.com/kentknowsme/docs-kentknowsme-com
github                         /Users/ne0crank/git/github                         (none)                                  
gitlab                         /Users/ne0crank/git/gitlab                         (none)                                  
kentmschaeffer                 /Users/ne0crank/git/kentmschaeffer                 https://github.com/kentknowsme/kentmschaeffer.git, https://github.com/kentknowsme/kentmschaeffer.git
purplepenguin-pro              /Users/ne0crank/git/purplepenguin-pro              (none)                                  
rag-soho-cloudflare            /Users/ne0crank/git/github/rag-soho-cloudflare     https://github.com/alittlealohallc/rag-soho-cloudflare.git, https://github.com/alittlealohallc/rag-soho-cloudflare.git
serverless-research            /Users/ne0crank/git/github/serverless-research     https://github.com/alittlealohallc/serverless-research.git, https://github.com/alittlealohallc/serverless-research.git
tools-alittlealoha-findata     /Users/ne0crank/git/github/tools-alittlealoha-findata https://github.com/alittlealohallc/tools-alittlealoha-findata, https://github.com/alittlealohallc/tools-alittlealoha-findata
tools-alittlealohallc-skills   /Users/ne0crank/git/github/tools-alittlealohallc-skills https://github.com/alittlealohallc/tools-alittlealohallc-skills.git, https://github.com/alittlealohallc/tools-alittlealohallc-skills.git
USBArmyKnife                   /Users/ne0crank/git/github/USBArmyKnife            https://github.com/i-am-shodan/USBArmyKnife.git, https://github.com/i-am-shodan/USBArmyKnife.git
vuejs-masterclass-2024         /Users/ne0crank/git/github/vuejs-masterclass-2024  https://github.com/kentknowsme/vuejs-masterclass-2024, https://github.com/kentknowsme/vuejs-masterclass-2024
writing-artifacts              /Users/ne0crank/git/writing-artifacts              https://github.com/kentknowsme/writing-artifacts.git, https://github.com/kentknowsme/writing-artifacts.git
www-alittlealoha-pro           /Users/ne0crank/git/www-alittlealoha-pro           https://github.com/alittlealohallc/www-alittlealoha-pro.git, https://github.com/alittlealohallc/www-alittlealoha-pro.git
www-kentknowsme-com            /Users/ne0crank/git/www-kentknowsme-com            https://github.com/kentknowsme/www-kentknowsme-com.git, https://github.com/kentknowsme/www-kentknowsme-com.git
www.kentknowsme.com            /Users/ne0crank/git/www.kentknowsme.com            https://github.com/kentknowsme/www.kentknowsme.com, https://github.com/kentknowsme/www.kentknowsme.com
zsh-syntax-highlighting        /Users/ne0crank/git/zsh-syntax-highlighting        https://github.com/zsh-users/zsh-syntax-highlighting.git, https://github.com/zsh-users/zsh-syntax-highlighting.git
```

#### Test 5 Exit Code: 0
#### Test 5 Script Logic: Pass

---

### Checklist Test 6 

**Note**: I changed the `minLen` of `appId` to 3

#### Test 6a: No Changes to import file

```
> python mvrepo-v2-phase1.py -f test-repos.csv           
[INFO] Building repository index...
[INFO] Repository index built: 29 repos found
Processing CSV: test-repos.csv

[INFO] CSV header: ['old_name', 'new_name', 'organization', 'destination']
Line 2: my-old-app → client-utahfiber-landing
[INFO] Validating new_name='client-utahfiber-landing', old_name='my-old-app'
[INFO] ✓ Name valid: client-utahfiber-landing
  ✓ Name valid: client-utahfiber-landing

Line 3: OldRepoName → tools-aloha-scripts
[INFO] Validating new_name='tools-aloha-scripts', old_name='OldRepoName'
[INFO] ✓ Name valid: tools-aloha-scripts
  ✓ Name valid: tools-aloha-scripts

Line 4: another_repo → template-github-demo
[INFO] Validating new_name='template-github-demo', old_name='another_repo'
[INFO] ✓ Name valid: template-github-demo
  ✓ Name valid: template-github-demo
```

============================================================
CSV Processing Summary:
  Total rows: 3
  Success: 3
  Failed: 0

#### Test 6a Exit Code: 0
#### Test 6a Script Logic: Pass

#### Test 6b: Changed one line to fail

python mvrepo-v2-phase1.py -f test-repos.csv
[INFO] Building repository index...
[INFO] Repository index built: 29 repos found
Processing CSV: test-repos.csv

[INFO] CSV header: ['old_name', 'new_name', 'organization', 'destination']
Line 2: my-old-app → client-utahfiber-landing
[INFO] Validating new_name='client-utahfiber-landing', old_name='my-old-app'
[INFO] ✓ Name valid: client-utahfiber-landing
  ✓ Name valid: client-utahfiber-landing

Line 3: OldRepoName → tools-aloha-s
[INFO] Validating new_name='tools-aloha-s', old_name='OldRepoName'
[ERROR] ✗ Validation error: appId 's' length must be 3-20 chars
  ✗ Validation error: appId 's' length must be 3-20 chars

Line 4: another_repo → template-github-demo
[INFO] Validating new_name='template-github-demo', old_name='another_repo'
[INFO] ✓ Name valid: template-github-demo
  ✓ Name valid: template-github-demo


============================================================
CSV Processing Summary:
  Total rows: 3
  Success: 2
  Failed: 1

Failed rows:
  Line 3: ✗ Validation error: appId 's' length must be 3-20 chars

#### Test 6b Exit Code: 0
#### Test 6b Script Logic: Pass

### Checklist Test 7: 

> ls -la .mvrepo
total 0
drwxr-xr-x  2 ne0crank  staff   64 Aug 18 10:42 .
drwxr-xr-x  8 ne0crank  staff  256 Aug 18 11:29 ..

#### Test 7 Exit Code: 0
#### Test 7 Script Logic: Fail: No log file or log entries

---

## Additional Notes and Bugs and Issues

### General Script Display Asks

- **Ask1**: Convert all special symbols in entire script to UTF-8 / Color-coding
    - **Before**: special `✓` marks do not always display properly

```
[INFO] ✓ Name valid: client-utahfiber-landing
✓ Name valid: client-utahfiber-landing
```

    - **After**: `[VALID]` showing in green color

```
[INFO] [VALID] New Name: client-utahfiber-landing
[VALID] New Name: client-utahfiber-landing
```

- **Ask2**: Display repos in two rows to avoid wordwrap; display `$HOME` or `/Users/ne0crank` as `~/` to shorten
    - **Before**: Test 4 & Test 5: wordwrap

```
## Test 4:
  Remotes: ['https://github.com/kentknowsme/purplepenguin-pro.git', 'https://github.com/kentknowsme/purplepenguin-pro.git']

# Test 5:
Folder Name                    Path                                               Remotes                                 
------------------------------------------------------------------------------------------------------------------------
aiprompts                      /Users/ne0crank/git/github/aiprompts               https://github.com/TweekFawkes/prompts.git, https://github.com/TweekFawkes/prompts.git

```

    - **After**: Test 4 & Test 5: no wordwrap, no quotation or array chars, shorter path

```
# Test 4:
  Remotes:  https://github.com/kentknowsme/purplepenguin-pro.git
            https://github.com/kentknowsme/purplepenguin-pro.git

# Test 5:
Folder Name                    Path                                 Remotes                                 
------------------------------------------------------------------------------------------------------------------------
aiprompts                      ~/git/github/aiprompts               https://github.com/TweekFawkes/prompts.git
                                                                    https://github.com/TweekFawkes/prompts.git
```

- **Ask3**: Change letter selections for Options
    - **Before**: non-related characters used:

```
  - Accept lowercase (y)
  - Choose suggestion (1-4)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (n)
```

    - **After**: related characters used:

```
  - Accept lowercase (l)
  - Choose suggestion (1-4)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (x)
```

### Checklist Test 4

- **Fail1**: "Collision detected" warnings shown twice with exact same message unless the first is a `warning` message usually only showing in log?

```
> python mvrepo-v2-phase1.py -n client-purplepenguin-www                      
[INFO] Building repository index...
[INFO] Repository index built: 29 repos found
[INFO] Validating new_name='client-purplepenguin-www', old_name='None'
[WARNING] ✗ Collision detected!
  Existing name (case): client-purplepenguin-www
  Folder: /Users/ne0crank/git/github/client-purplepenguin-www
  Remotes: ['https://github.com/kentknowsme/purplepenguin-pro.git', 'https://github.com/kentknowsme/purplepenguin-pro.git']

Suggestions:
  1. client-purplepenguin-www-v2
  2. client-purplepenguin-www-v3
  3. client-purplepenguin-www-alt

Options:
  - Choose suggestion (1-3)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (n)

✗ Collision detected!
  Existing name (case): client-purplepenguin-www
  Folder: /Users/ne0crank/git/github/client-purplepenguin-www
  Remotes: ['https://github.com/kentknowsme/purplepenguin-pro.git', 'https://github.com/kentknowsme/purplepenguin-pro.git']

Suggestions:
  1. client-purplepenguin-www-v2
  2. client-purplepenguin-www-v3
  3. client-purplepenguin-www-alt

Options:
  - Choose suggestion (1-3)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (n)
```

- **Fix1a**: Expand message for clarification

```
[WARNING] ✗ Collision detected!
  New name (lowercase): client-purplepenguin-s
  Existing name (present case): client-purplepenguin-s
```

- **Fix1b**: Expand and Consolidate Messages, then provide additional info and suggestions

```
[WARNING] ✗ Collision detected between New name and an existing folder/repo!
  New name (lowercase): client-purplepenguin-s
  Existing name (present case): client-purplepenguin-s

[ERROR] ✗ Validation: appId (3rd segment) 's' length must be 3-20 chars
  New name (lowercase): client-purplepenguin-s

  Folder: /Users/ne0crank/git/github/client-purplepenguin-www
  Remotes: ['https://github.com/kentknowsme/purplepenguin-pro.git', 'https://github.com/kentknowsme/purplepenguin-pro.git']

Suggestions:
  1. client-purplepenguin-www-v2
  2. client-purplepenguin-www-v3
  3. client-purplepenguin-www-alt

Options:
  - Choose suggestion (1-3)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (n)
```

- **Fail2**: "Collision detected" warnings shown twice with exact same message

```
[WARNING] ✗ Collision detected!
  Existing name (case): client-purplepenguin-s
```

- **Fix1a**: Expand message for clarification

```
[WARNING] ✗ Collision detected!
  New name (lowercase): client-purplepenguin-s
  Existing name (present case): client-purplepenguin-s
```

---

### Collision Detection Rules

- **Fail**: Duplication of information

```
✗ Collision detected!
  Existing name (case): client-utahfiber-landing
  Folder: ~/git/github/client-utahfiber-landing
  Remotes: ['git@github.com:utahfiber/client-utahfiber-landing.git']

⚠ The new name matches an existing folder/repo.
  Existing case: client-utahfiber-landing
  New name (lowercase): client-utahfiber-landing

Suggestions:
  1. Use lowercase version: client-utahfiber-landing
  2. Add variant: client-utahfiber-landing-v2
  3. Add variant: client-utahfiber-landing-v3
  4. Add variant: client-utahf-landing

Options:
  - Accept lowercase (y)
  - Choose suggestion (1-4)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (n)
```

- **Fix**: Replace Warning Section with same info in Error section:

```
```
✗ Collision detected!
  New name (lowercase): client-utahfiber-landing
  Existing name (case): client-utahfiber-landing
  Folder: ~/git/github/client-utahfiber-landing
  Remotes: ['git@github.com:utahfiber/client-utahfiber-landing.git']
```

- **Fail**: Invalid option provided under Suggestions (all instances of `client-utahfiber-landing` displayed are in lower-case, so offering to use the lower-case version is not a valid fix/option)

```
Suggestions:
  1. Use lowercase version: client-utahfiber-landing
  2. Add variant: client-utahfiber-landing-v2
  3. Add variant: client-utahfiber-landing-v3
  4. Add variant: client-utahf-landing

Options:
  - Accept lowercase (y)
  - Choose suggestion (1-4)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (n)
```

- **Fix**: Remove First Suggestion and First Option (invalid option when both names are exactly same chars, same case):

```
Suggestions:
  2. Add variant: client-utahfiber-landing-v2
  3. Add variant: client-utahfiber-landing-v3
  4. Add variant: client-utahf-landing

Options:
  - Choose suggestion (1-4)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (n)
  ```

---

### Validation Rules

**Note**: Rule for `AppId` has been edited to: `3-20 alphanumeric chars`

- **Fail**: Detection of case is not working properly (see example shown under ### Collision Detection Rules)

```
✗ Collision detected!
  Existing name (case): client-utahfiber-landing
  Folder: ~/git/github/client-utahfiber-landing
  Remotes: ['git@github.com:utahfiber/client-utahfiber-landing.git']

⚠ The new name matches an existing folder/repo.
  Existing case: client-utahfiber-landing
  New name (lowercase): client-utahfiber-landing

Suggestions:
  1. Use lowercase version: client-utahfiber-landing
  2. Add variant: client-utahfiber-landing-v2
  3. Add variant: client-utahfiber-landing-v3
  4. Add variant: client-utahf-landing

Options:
  - Accept lowercase (y)
  - Choose suggestion (1-4)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (n)
```

- **Fix**: Correct case detection so that the proper issues are found and proper instructions given to user

```
✗ Collision detected!
  Existing name (case): client-utahfiber-landing
  Folder: ~/git/github/client-utahfiber-landing
  Remotes: ['git@github.com:utahfiber/client-utahfiber-landing.git']

⚠ The new name matches an existing folder/repo.
  Existing case: client-utahfiber-landing
  New name (lowercase): client-utahfiber-landing

Suggestions:
  2. Add variant: client-utahfiber-landing-v2
  3. Add variant: client-utahfiber-landing-v3
  4. Add variant: client-utahf-landing

Options:
  - Choose suggestion (1-4)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (n)
```

---

### Handling User Responses

- **Fail**: User Responses here do not match those in actual script

```
# example in this section
Choose an option:
(y) - Use lowercase version
(1) - Use suggestion: client-utahfiber-landing-v2
(2) - Use suggestion: client-utahfiber-landing-v3
(3) - Use suggestion: client-utahf-landing
(c) - Enter custom name
(s) - Show existing repos
(n) - Exit

# example in phase 1 script
Options:
  - Accept lowercase (y)
  - Choose suggestion (1-4)
  - Enter custom name (c)
  - Show existing repos (s)
  - Exit (n)
```

- **Fix**: Update script to match example in this section