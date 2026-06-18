-- Optional AppleScript wrapper for installing the Finder Quick Actions.
-- Prefer running ./install.zsh from Terminal; this file is here for Script Editor users.

set repoPath to POSIX path of (choose folder with prompt "Choose the heic2jpg repository folder")
do shell script quoted form of (repoPath & "install.zsh")
display dialog "HEIC → JPG Finder Quick Actions installed." buttons {"OK"} default button "OK"
