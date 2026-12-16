# resume-kit

Build ATS-safe, one-page resumes (PDF via LaTeX, plus Word) from one facts file, with Antigravity (agy) asking you the questions. Made for Windows 10/11.

Your personal data never goes in this repo. It lives in a `me` folder on your PC (`C:\Users\<you>\resume-kit\me`), outside OneDrive, and git ignores it.

## Install

**With agy** (easiest): open agy, signed in with Google, and send:

> Install resume-kit from https://github.com/JasonJosephIT/resume-kit by following its README.

The install is this one PowerShell command. It downloads the kit to `C:\Users\<you>\resume-kit` and opens a new window called **resume-kit**, where setup continues. (An agent installing this for the user: run it, then tell the user to continue in that window.)

```powershell
irm https://raw.githubusercontent.com/JasonJosephIT/resume-kit/main/install.ps1 | iex
```

**Without agy:** press the Windows key, type `PowerShell`, press Enter, then paste the command above and press Enter.

## What happens next

1. The **resume-kit** window installs what it needs: Python (if missing), a few Python packages, and tectonic, a small LaTeX program (about 22 MB). About 5 minutes. No admin rights needed.
2. If agy isn't installed yet, it installs it. If it says to close the window and open it again, double-click `start.cmd` in `C:\Users\<you>\resume-kit`.
3. agy starts and looks for your `me` folder (sent by email or Google Drive). Save it to Downloads or Desktop first. No folder? It builds one with you from your old resume.
4. It builds your resumes and asks you any open questions. Just answer in the chat.

Your resumes are in `C:\Users\<you>\resume-kit\me\resumes\`, named `First-Last-Resume-<Lane>.pdf`, one per job type. Upload the PDF. Use the `.docx` only when a site asks for Word.

## Later

- Something changed ("my license expires in 2028"): double-click `start.cmd` and say so. It updates `me\facts.yml` and rebuilds.
- Rebuild without agy: double-click `build.cmd`.
- Find jobs: in the resume-kit window, say "find me jobs". It searches job boards for each resume type with Tavily (needs a Tavily API key in `me\.env`; each search costs 1 credit, capped at 20 per run) and writes `me\jobs\shortlist.md`. New postings also land on your job board.
- Job board: open `me\jobs\job-board.xlsx` in Excel. Each job type has its own tab of new leads; pick a Status from the dropdown and the job moves to **In Progress** or **Archive** the next time the agent updates the board. Or just tell agy "I applied to J007" or "what should I follow up on?". Close the file in Excel before asking agy to update it.
- Applying for jobs with agy's help: use a normal agy session, not the resume-kit window.

Windows hides file extensions by default, so `start.cmd` may show as just `start`.

## About the resume-kit window

`start.cmd` runs `agy --dangerously-skip-permissions`, so you don't have to click "allow" on every setup step. In that window the agent may only work inside the kit folder, may not browse or fill in web forms, and may not send anything over the network beyond setup (see `AGENTS.md`). These rules are instructions to the agent, not a lock.

## What's inside

| File | What it does |
|---|---|
| `install.ps1` | Downloads the kit to `C:\Users\<you>\resume-kit` and opens `start.cmd` |
| `start.cmd` | Runs setup once, then opens agy for the resume session |
| `setup-windows.ps1` / `setup.cmd` | One-time install: Python (per-user), packages, tectonic 0.17.0 (checksum-verified) into `bin\` |
| `build.cmd` / `make_resumes.py` | Build all resumes from `me\facts.yml` |
| `search_jobs.py` | Tavily job search per lane, credit-capped, writes `me\jobs\shortlist.md` |
| `.agents/skills/kjk-search/SKILL.md` | How the agent saves your Tavily key and runs the job search |
| `job_board.py` | Keeps `me\jobs\job-board.xlsx`: imports new leads, moves jobs between tabs by Status, never overwrites what you typed |
| `.agents/skills/kjk-board/SKILL.md` | How the agent reads and updates the job board |
| `templates/resume.tex` | PDF layout: one column, no tables or images, no hyphenation |
| `AGENTS.md` | Rules the agent must follow |
| `.agents/skills/kjk-resume/SKILL.md` | How the agent finds your `me` folder, asks questions, and rebuilds |
| `examples/facts.example.yml` | Made-up example of the facts format |

Not in git: `me\` (your facts, questions, resumes, job shortlist and job board, Tavily key in `me\.env`) and `bin\` (tectonic, Python pointer).

## Mac or Linux

Install `tectonic` and Python 3, run `pip install pyyaml python-docx pypdf`, then `python3 make_resumes.py`.
