# grabline

Grabline starts a Bash session that remembers up to 50 recent terminal output
lines in `/dev/shm`. Use **Ctrl+Up** to insert a line at the current prompt and
press it again to cycle through older lines. This is handy for reusing a path
or a value printed by another command.

## Requirements

Use a Linux terminal with Bash, Perl, `script` from util-linux, `realpath`,
`grep`, `sed`, and a writable `/dev/shm`. The terminal must send a distinct
Ctrl+Up key sequence for Bash to recognize the shortcut.

## Run it

Clone the repository and start a separate Grabline session:

```bash
git clone https://github.com/AlbertSabirzianov/grabline.git
cd grabline
bash grabline.sh
```

Try `printf '%s\n' /tmp/first.txt /tmp/second.txt`, then press **Ctrl+Up** at
the next prompt. The latest output line is inserted as editable text. Press
**Ctrl+Up** again to replace that insertion with an older line. Check the
prompt before pressing Enter.

Type `exit` or press **Ctrl+D** at an empty prompt to leave the session.
Grabline removes its temporary buffer when the wrapper exits.
