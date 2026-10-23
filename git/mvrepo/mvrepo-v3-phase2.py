#!/usr/bin/env python3
"""
mvrepo-v3-phase2.py — Naming Convention Validator (Phase 2, Interactive Stubs)

CHANGES FROM v3-phase1:
- Added interactive mode stub (structure for Phase 3)
- Enhanced collision detection with case analysis
- Added support for checking if old_name matches existing
- Prepared for remote URL validation (Phase 3)
- Added org support with env var fallback
- Organized validator class for Phase 3 batch operations

Phase 3 will implement:
  - Accept user input (y/n/c/s/1-3)
  - Re-validate on custom input
  - Batch atomic transactions
  - Remote URL sync checking

Exit Codes:
  0: Success (name valid, no collisions)
  1: Validation failed (name violates rules)
  2: Collision detected (name exists, case-insensitive)
  3: CSV batch error (one or more rows failed)
  4: Fatal error (missing config, unreadable dirs)
"""

import json
import os
import sys
import re
import argparse
import subprocess
from pathlib import Path
from datetime import datetime
from typing import Dict, List, Tuple, Optional
import logging

# ANSI colors
class Color:
    GREEN = '\033[0;32m'
    RED = '\033[0;31m'
    YELLOW = '\033[1;33m'
    BLUE = '\033[0;34m'
    CYAN = '\033[0;36m'
    BOLD = '\033[1m'
    RESET = '\033[0m'

def abbrev_path(path_str: str) -> str:
    """Abbreviate path: /Users/ne0crank/... → ~/..."""
    home = str(Path.home())
    if path_str.startswith(home):
        return '~' + path_str[len(home):]
    return path_str

# Logger setup (separate console + file)
def setup_logger(log_file: Path) -> logging.Logger:
    """Configure file and console logging (no duplication)."""
    logger = logging.getLogger('naming_validator')
    logger.setLevel(logging.DEBUG)
    
    logger.handlers = []
    
    console_handler = logging.StreamHandler(sys.stdout)
    console_handler.setLevel(logging.INFO)
    console_fmt = logging.Formatter('%(message)s')
    console_handler.setFormatter(console_fmt)
    
    log_file.parent.mkdir(parents=True, exist_ok=True)
    file_handler = logging.FileHandler(log_file, mode='a')
    file_handler.setLevel(logging.DEBUG)
    file_fmt = logging.Formatter(
        '%(asctime)s [%(levelname)s] %(message)s',
        datefmt='%Y-%m-%d %H:%M:%S'
    )
    file_handler.setFormatter(file_fmt)
    
    logger.addHandler(console_handler)
    logger.addHandler(file_handler)
    return logger

class NamingValidator:
    """Validates repository names against naming conventions."""
    
    def __init__(self, rules_file: Path, log_file: Path, org: str = 'aloha'):
        self.logger = setup_logger(log_file)
        self.rules = self._load_rules(rules_file)
        self.org = self._resolve_org(org)
        self.repo_index = {}
        self._build_repo_index()
    
    def _resolve_org(self, org: str) -> str:
        """Resolve organization from arg, env var, or default."""
        # TODO: Phase 3 — read env.DEFAULT_ORG
        # for now, use provided org or default
        if org:
            return org
        env_org = os.environ.get('DEFAULT_ORG', 'aloha')
        return env_org
    
    def _load_rules(self, rules_file: Path) -> dict:
        """Load naming rules from JSON config."""
        try:
            with open(rules_file, 'r') as f:
                return json.load(f)
        except FileNotFoundError:
            self.logger.error(f"[FATAL] Rules file not found: {rules_file}")
            sys.exit(4)
        except json.JSONDecodeError as e:
            self.logger.error(f"[FATAL] Invalid JSON in rules file: {e}")
            sys.exit(4)
    
    def _build_repo_index(self) -> None:
        """Scan ~/git, ~/git/github, ~/git/gitlab and build index of existing repos."""
        self.logger.debug("Building repository index...")
        
        base_dirs = [
            Path(d).expanduser() for d in self.rules.get('baseDirs', [])
        ]
        
        for base_dir in base_dirs:
            if not base_dir.exists():
                self.logger.debug(f"Base dir does not exist (skipping): {base_dir}")
                continue
            
            for folder in base_dir.iterdir():
                if not folder.is_dir() or folder.name.startswith('.'):
                    continue
                
                folder_name = folder.name
                folder_lower = folder_name.lower()
                
                remotes = self._get_remotes(folder)
                
                self.repo_index[folder_lower] = {
                    'name': folder_name,
                    'folder': str(folder),
                    'remotes': remotes
                }
                self.logger.debug(f"Indexed: {folder_lower} ({folder_name}) at {folder}")
        
        self.logger.info(f"[INFO] Repository index built: {len(self.repo_index)} repos found")
    
    def _get_remotes(self, folder: Path) -> List[str]:
        """Extract remote URLs from a git repository."""
        try:
            result = subprocess.run(
                ['git', 'remote', '-v'],
                cwd=folder,
                capture_output=True,
                text=True,
                timeout=5
            )
            if result.returncode != 0:
                return []
            
            remotes = []
            seen = set()
            for line in result.stdout.strip().split('\n'):
                if line:
                    parts = line.split()
                    if len(parts) >= 2 and parts[1] not in seen:
                        remotes.append(parts[1])
                        seen.add(parts[1])
            return remotes
        except Exception as e:
            self.logger.debug(f"Failed to get remotes for {folder}: {e}")
            return []
    
    def _sanitize_name(self, name: str) -> str:
        """Remove special characters and lowercase."""
        sanitized = re.sub(r'[^a-zA-Z0-9]+', '', name).lower()
        return sanitized
    
    def _parse_name(self, name: str) -> Tuple[bool, List[str], Optional[str]]:
        """Parse name into segments."""
        sanitized = self._sanitize_name(name)
        
        if not sanitized:
            return False, [], "Name contains no valid characters"
        
        segments = name.lower().split('-')
        segments = [s for s in segments if s]
        
        if len(segments) < 3:
            return False, segments, f"Name must have 3-4 segments, got {len(segments)}"
        
        if len(segments) > 4:
            return False, segments, f"Name must have 3-4 segments, got {len(segments)}"
        
        return True, segments, None
    
    def _validate_segments(self, segments: List[str]) -> Tuple[bool, Optional[str]]:
        """Validate each segment against rules."""
        if not segments or len(segments) < 3:
            return False, "Invalid segment count"
        
        preface = segments[0]
        valid_prefaces = self.rules.get('prefaceIds', [])
        if preface not in valid_prefaces:
            return False, f"prefaceId '{preface}' not in allowed list: {valid_prefaces}"
        
        segment_rules = self.rules.get('segments', {})
        
        # Validate clientId (segment 1)
        client = segments[1]
        client_rule = segment_rules.get('clientId', {})
        if not (client_rule.get('minLen', 0) <= len(client) <= client_rule.get('maxLen', 255)):
            return False, f"clientId '{client}' length must be {client_rule.get('minLen')}-{client_rule.get('maxLen')} chars"
        if not re.match(client_rule.get('pattern', '^.*$'), client):
            return False, f"clientId '{client}' contains invalid characters"
        
        # Validate appId (segment 2)
        app = segments[2]
        app_rule = segment_rules.get('appId', {})
        if not (app_rule.get('minLen', 0) <= len(app) <= app_rule.get('maxLen', 255)):
            return False, f"appId '{app}' length must be {app_rule.get('minLen')}-{app_rule.get('maxLen')} chars"
        if not re.match(app_rule.get('pattern', '^.*$'), app):
            return False, f"appId '{app}' contains invalid characters"
        
        # Validate projectId (segment 3, optional)
        if len(segments) == 4:
            project = segments[3]
            project_rule = segment_rules.get('projectId', {})
            if not (project_rule.get('minLen', 0) <= len(project) <= project_rule.get('maxLen', 255)):
                return False, f"projectId '{project}' length must be {project_rule.get('minLen')}-{project_rule.get('maxLen')} chars"
            if not re.match(project_rule.get('pattern', '^.*$'), project):
                return False, f"projectId '{project}' contains invalid characters"
        
        return True, None
    
    def _check_total_length(self, name: str) -> Tuple[bool, Optional[str]]:
        """Check total name length."""
        max_len = self.rules.get('totalMaxLen', 100)
        if len(name) > max_len:
            return False, f"Total name length {len(name)} exceeds max {max_len}"
        return True, None
    
    def _reconstruct_name(self, segments: List[str]) -> str:
        """Reconstruct name from segments with hyphens."""
        return '-'.join(segments)
    
    def _check_collision(self, name: str) -> Tuple[bool, Optional[Dict]]:
        """Check if name (case-insensitive) already exists."""
        name_lower = name.lower()
        
        if name_lower in self.repo_index:
            collision = self.repo_index[name_lower]
            return False, collision
        
        return True, None
    
    def _check_old_name_match(self, old_name: Optional[str], canonical_name: str) -> Tuple[bool, str]:
        """
        Check if old_name matches an existing folder (case-insensitive).
        Returns (is_exact_match, match_status)
        
        Match status can be:
          - "exact": old_name matches existing exactly
          - "case-mismatch": same name, different case
          - "not-found": old_name doesn't match any existing folder
        """
        if not old_name:
            return False, "not-found"
        
        old_lower = old_name.lower()
        
        if old_lower not in self.repo_index:
            return False, "not-found"
        
        existing = self.repo_index[old_lower]
        if existing['name'] == old_name:
            return True, "exact"
        else:
            return True, "case-mismatch"
    
    def _generate_suggestions(self, base_segments: List[str]) -> List[str]:
        """Generate suggestions by tweaking segments."""
        suggestions = []
        
        if len(base_segments) == 3:
            suggestions.append('-'.join(base_segments + ['v2']))
            suggestions.append('-'.join(base_segments + ['v3']))
        elif len(base_segments) == 4:
            suggestions.append('-'.join(base_segments[:3] + ['v2']))
            suggestions.append('-'.join(base_segments[:3] + ['v3']))
        
        if len(base_segments[2]) > 5:
            shortened = base_segments[:2] + [base_segments[2][:5]]
            suggestions.append('-'.join(shortened))
        else:
            suggestions.append('-'.join(base_segments + ['alt']))
        
        return suggestions[:3]
    
    def _format_remotes(self, remotes: List[str]) -> str:
        """Format remotes for display."""
        if not remotes:
            return "(none)"
        return ', '.join(remotes[:2])
    
    def validate(self, new_name: str, old_name: Optional[str] = None, interactive: bool = False) -> Tuple[int, str]:
        """
        Validate a name. Returns (exit_code, message).
        
        Phase 2: Structure for interactive mode (Phase 3 will implement input handling)
        """
        self.logger.debug(f"Validating new_name='{new_name}', old_name='{old_name}', interactive={interactive}")
        
        # Parse segments
        valid, segments, error = self._parse_name(new_name)
        if not valid:
            msg = f"{Color.RED}[ERROR]{Color.RESET} {error}"
            self.logger.error(msg)
            return 1, msg
        
        self.logger.debug(f"Segments: {segments}")
        
        # Validate segments
        valid, error = self._validate_segments(segments)
        if not valid:
            msg = f"{Color.RED}[ERROR]{Color.RESET} {error}"
            self.logger.error(msg)
            return 1, msg
        
        # Reconstruct canonical name
        canonical_name = self._reconstruct_name(segments)
        self.logger.debug(f"Canonical name: {canonical_name}")
        
        # Check total length
        valid, error = self._check_total_length(canonical_name)
        if not valid:
            msg = f"{Color.RED}[ERROR]{Color.RESET} {error}"
            self.logger.error(msg)
            return 1, msg
        
        # Check for collisions
        no_collision, collision = self._check_collision(canonical_name)
        if not no_collision:
            # Phase 2: Analyze collision type
            old_match_found, old_match_status = self._check_old_name_match(old_name, canonical_name)
            
            msg_parts = [
                f"{Color.RED}[ERROR]{Color.RESET} Collision detected!",
                f"  New name (lowercase): {canonical_name}",
                f"  Existing name (case): {collision['name']}",
                f"  Folder: {abbrev_path(collision['folder'])}"
            ]
            
            for remote in collision['remotes']:
                msg_parts.append(f"  Remote: {remote}")
            
            msg_parts.append("")
            
            # Phase 2: Determine if we should suggest "lowercase" option
            suggest_lowercase = (
                old_match_found and 
                old_match_status == "case-mismatch" and
                canonical_name.lower() == collision['name'].lower()
            )
            
            suggestions = self._generate_suggestions(segments)
            
            msg_parts.append(f"{Color.CYAN}Suggestions:{Color.RESET}")
            if suggest_lowercase:
                msg_parts.append(f"  0. Use lowercase version: {canonical_name}")
            
            for i, suggestion in enumerate(suggestions, start=(1 if suggest_lowercase else 1)):
                msg_parts.append(f"  {i}. {suggestion}")
            
            msg_parts.append("")
            msg_parts.append(f"{Color.CYAN}Options:{Color.RESET}")
            if suggest_lowercase:
                msg_parts.append(f"  - Accept lowercase (l)")
            msg_parts.append(f"  - Choose suggestion (1-{len(suggestions)})")
            msg_parts.append(f"  - Enter custom name (c)")
            msg_parts.append(f"  - Show existing repos (s)")
            msg_parts.append(f"  - Exit (x)")
            
            # Phase 3 TODO: If interactive, loop for user input here
            # if interactive:
            #     while True:
            #         choice = input(f"{Color.CYAN}Your choice: {Color.RESET}")
            #         if choice == 'l' and suggest_lowercase:
            #             return self.validate(canonical_name, old_name, interactive)
            #         elif choice in ['1', '2', '3']:
            #             idx = int(choice) - (1 if suggest_lowercase else 1)
            #             if idx < len(suggestions):
            #                 return self.validate(suggestions[idx], old_name, interactive)
            #         elif choice == 'c':
            #             custom = input(f"{Color.CYAN}Enter custom name: {Color.RESET}")
            #             return self.validate(custom, old_name, interactive)
            #         elif choice == 's':
            #             self.show_repos()
            #         elif choice == 'x':
            #             return 2, "User exited"
            #         else:
            #             print(f"{Color.YELLOW}[WARN]{Color.RESET} Invalid choice")
            
            msg = '\n'.join(msg_parts)
            self.logger.warning(msg)
            return 2, msg
        
        # Success
        msg = f"{Color.GREEN}[VALID]{Color.RESET} Name valid: {canonical_name}"
        self.logger.info(msg)
        return 0, msg
    
    def show_repos(self, filter_preface: Optional[str] = None) -> None:
        """Display all indexed repositories in table format."""
        print(f"\n{Color.BOLD}Indexed Repositories:{Color.RESET}\n")
        
        if not self.repo_index:
            print("No repositories found.")
            return
        
        print(f"{'Folder Name':<30} {'Path':<35} {'Remotes':<50}")
        print("-" * 115)
        
        for lower_name in sorted(self.repo_index.keys()):
            repo = self.repo_index[lower_name]
            name = repo['name']
            folder = abbrev_path(repo['folder'])
            remotes_str = self._format_remotes(repo['remotes'])
            
            print(f"{name:<30} {folder:<35} {remotes_str:<50}")
        
        print()

def main():
    parser = argparse.ArgumentParser(
        description='Validate repository names against naming conventions',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__
    )
    
    parser.add_argument('-n', '--name', type=str, help='New repository name to validate')
    parser.add_argument('-o', '--org', type=str, help='Organization/user name (default: env DEFAULT_ORG or aloha)')
    parser.add_argument('-f', '--file', type=str, help='CSV file with repos to validate')
    parser.add_argument('--show-repos', action='store_true', help='Show all indexed repositories')
    parser.add_argument('--filter', type=str, help='Filter repos by prefaceId')
    parser.add_argument('-i', '--interactive', action='store_true', help='Interactive mode (Phase 3)')
    parser.add_argument('-d', '--dry-run', action='store_true', help='Dry-run mode')
    
    args = parser.parse_args()
    
    script_dir = Path(__file__).parent
    rules_file = script_dir / 'naming-rules.json'
    log_dir = Path.home() / '.mvrepo'
    log_file = log_dir / f'validator-{datetime.now().strftime("%Y-%m-%d")}.log'
    
    org = args.org or os.environ.get('DEFAULT_ORG', 'aloha')
    validator = NamingValidator(rules_file, log_file, org)
    
    if args.show_repos:
        validator.show_repos(filter_preface=args.filter)
        return 0
    
    if args.name:
        exit_code, message = validator.validate(args.name, interactive=args.interactive)
        print(message)
        return exit_code
    
    if args.file:
        csv_path = Path(args.file)
        if not csv_path.exists():
            print(f"{Color.RED}[ERROR]{Color.RESET} CSV file not found: {csv_path}")
            return 4
        
        print(f"{Color.CYAN}[INFO]{Color.RESET} Processing CSV: {csv_path}\n")
        
        failed_rows = []
        success_count = 0
        
        with open(csv_path, 'r') as f:
            lines = f.readlines()
        
        if not lines:
            print(f"{Color.RED}[ERROR]{Color.RESET} CSV file is empty")
            return 4
        
        header = lines[0].strip().split(',')
        validator.logger.info(f"CSV header: {header}")
        
        for line_num, line in enumerate(lines[1:], start=2):
            line = line.strip()
            if not line:
                continue
            
            parts = [p.strip() for p in line.split(',')]
            old_name = parts[0] if len(parts) > 0 else None
            new_name = parts[1] if len(parts) > 1 else None
            
            if not new_name:
                print(f"{Color.YELLOW}[WARN]{Color.RESET} Line {line_num}: Missing new_name, skipping")
                failed_rows.append((line_num, "Missing new_name"))
                continue
            
            print(f"{Color.CYAN}[INFO]{Color.RESET} Line {line_num}: {old_name} → {new_name}")
            exit_code, message = validator.validate(new_name, old_name)
            
            if exit_code != 0:
                failed_rows.append((line_num, message))
                print(f"  {message}\n")
            else:
                success_count += 1
                print(f"  {message}\n")
        
        total = len(lines) - 1
        print(f"\n{Color.CYAN}{'='*60}{Color.RESET}")
        print(f"CSV Processing Summary:")
        print(f"  Total rows: {total}")
        print(f"  Success: {success_count}")
        print(f"  Failed: {len(failed_rows)}")
        
        if failed_rows:
            print(f"\n{Color.RED}Failed rows:{Color.RESET}")
            for line_num, error in failed_rows:
                print(f"  Line {line_num}")
            return 3
        
        return 0
    
    parser.print_help()
    return 0

if __name__ == '__main__':
    sys.exit(main())