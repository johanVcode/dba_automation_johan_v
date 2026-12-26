# DBA Automation: automating a database operations environment

> DBAD26, Automation och skripting. A company still does recurring DBA tasks by hand.
> This repo automates them with **Bash** and **Ansible**, in a simulated DB environment.

## Tasks

| Task | What | Status |
|---|---|---|
| 1.1 | Bash: log analysis → report file | ✅ |
| 1.2 | Bash: change a config value | ✅ |
| 1.3 | Ansible: directory, config file, permissions | ⏳ |
| 1.4 | Git: small commits + this README | ⏳ |
| 1.5 | GenAI as support (see LLM usage) | ⏳ |
| 3.1 | VG: preconditions, error handling, arguments, idempotent | ⏳ Bash almost done, Ansible left |

## Quick start

**Needs:** Linux with Bash (tested on Oracle Linux 10). No sudo needed.

```bash
git clone https://github.com/johanVcode/dba_automation_johan_v.git
cd dba_automation_johan_v
```

Run everything from this folder, the scripts look for their files from here.

## Usage

### 1.1 Log analysis

Finds the real errors in a log and saves them in `reports/error_report.txt`.

```bash
bash scripts/log_analysis.sh                # uses logs/database.log
bash scripts/log_analysis.sh <other log>    # checks another log
```

![Normal run, a log without errors, and a missing log](images/02-log-analysis-tests.png)

### 1.2 Change a config value

You don't have to open the config file or remember any keys. The script shows you the way,
which makes it more beginner friendly and less prone to human error.

| You type | It does |
|---|---|
| `bash scripts/config_script.sh` | lists all the keys |
| `bash scripts/config_script.sh max_connections` | shows the value |
| `bash scripts/config_script.sh max_connections 200` | makes a backup, changes the value and checks it |

The backups are saved in `config/backups/` with date and time in the name.

## Highlights

**What if the value is typed wrong?** I kept thinking about typos. If I type `max_connections 100+`, the script
saves it and says SUCCESS, because it doesn't check if a value makes sense. I left this limit in, because right
now I don't know how to solve it, and that's down to lack of experience.

Most of what I know about config files comes from old games like Quake and Counter-Strike 1.6, with their `.cfg`
files. You type `sv_gravity 800`: a name and a value, the same idea as here. This is a limit I want to solve
myself, without AI, because it's going to be a fun one to test!

**Why I test for mistakes.** A good engineer assumes that mistakes can happen. I can't find them all myself,
and that's why you work in a team.

**Idempotent.** If the value is already right, nothing changes and no new backup is made:

```
$ bash scripts/config_script.sh max_connections 200
SUCCESS: new value has been added
$ bash scripts/config_script.sh max_connections 200
INFO: value is the same, nothing changed
```

**No backup, no change.** I locked the backup folder with `chmod 500` to test it.
The script stopped, and the value was still 100:

```
$ bash scripts/config_script.sh max_connections 300
cp: cannot create regular file './config/backups/...': Permission denied
ERROR: no backup was made
```

**A silent bug in the log script.** When the report was locked, it used to say
`OK: no errors found!`. Now it says what's wrong:

![The silent bug, fixed](images/01-silent-bug-fixed.png)

## Limits

| Limit | Why it matters | In production I would |
|---|---|---|
| Doesn't check if a value makes sense | a typo like `100+` is saved and says SUCCESS, but a real database might not start | allow only valid values for each key |
| A value with a pipe in it isn't saved | `sed` uses pipes itself, so one extra makes it flip out | stop that character before the change |
| Two changes in the same second share a backup name | the first backup is overwritten | make every name unique |
| Old backups are never deleted | the folder keeps growing | delete them after a set time |
| All keys are listed at once | too long with hundreds of keys | add a search |

**The pipe limit:** `sed` needs three of them, `s|find|replace|`: a start, a replacement and an end. If I type
`200|a` by mistake, there are four, and `sed` doesn't know where the value ends. The script says ERROR, shows
where the backup is, and the config isn't changed.

## Repo structure

```
├── README.md    ← you are here
├── config/      ← the simulated database config
├── images/      ← screenshots
├── logs/        ← the simulated database log
└── scripts/     ← Bash scripts
```

## LLM usage

LLM-assisted (Claude), reviewed by me.

- **Mine:** the design of the config script (list → value → change), the output and the timestamped backups.
- **From the LLM:** some of the syntax (`sed`, `cut`, `$#`, `-z`), parts of the regex and finding the
  silent bugs. It also helped with the language and drafted this README from my notes.
- **How I verified it:** I ran the scripts over and over and tested what happens when things go wrong.
- **Why not Copilot:** I want to learn the syntax by repetition, and be able to explain it in my own words.

I tested `grep` patterns myself until one listed the keys as an example of how I work:

![Testing grep patterns](images/03-grep-list-keys.png)

## Quote

> "I don't claim to know everything there is about nuclear engineering, but I can certainly share some knowledge."
> — Tyler Folse, nuclear engineer