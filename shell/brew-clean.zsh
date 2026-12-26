#!/bin/zsh


# kill all running brew processes
/usr/bin/pgrep -x brew | /usr/bin/xargs -r kill -9

# remove all Homebrew lock files
rm -f /usr/local/var/homebrew/locks/*.lock

echo "\nkilled brew processes and removed .lock files\n\n"
