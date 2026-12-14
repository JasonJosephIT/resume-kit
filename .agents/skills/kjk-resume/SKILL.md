---
name: kjk-resume
description: Set up and maintain the user's job resumes (one per lane in `me/facts.yml`). Use when the user asks to set up the resume tools, answer their resume questions, update a fact (job, date, license), or rebuild their resumes as PDF/DOCX.
---

# kjk-resume

The user's resumes are built from one file, `me/facts.yml`. You change facts there and then rebuild. You never edit the PDFs, the DOCX files, or the `.tex` files by hand.

<rules>
- Facts come only from the user's own answers in this chat or from `me/facts.yml`. Never invent a job, duty, date, number, license, tool, employer, or skill. If the user does not know, leave it `null`.
- Ask a question plainly. Do not suggest a likely answer ("probably 2022, right?"). A guess the user agrees to is worse than a blank.
- Each answer has four valid outcomes: the user confirms it, the user corrects it, it should not be on the resume, or "I don't know". For "I don't know", leave the field `null` and add `# user: doesn't know (YYYY-MM-DD)` next to it. Do not ask again in the same session.
- Never print license numbers, card numbers, a PTIN, an SSN, a date of birth, or a street address on a resume. Numbers go only in `me/facts.yml` for application forms.
- Wording may get stronger. Facts may not grow. "Assisted with residential electrical work" can become "Supported residential electrical installations", but it may not become "Led" or gain a number.
- Keep every resume to one page. If a rebuild warns that one runs over, shorten the wording, not the facts, and ask the user before dropping a job.
- `me/` is private. Never upload it, paste it into a website, or commit it to git.
</rules>

## A. First-time setup (Windows)

1. Check that `me\facts.yml` exists. The repo never contains it: the user got their `me` folder (or a zip of it) separately, for example by email or Google Drive.
   - If they have it, ask where it is and copy it into this folder as `me\` (it should contain `facts.yml` and usually `questions.md`). Check that `me/` is listed in `.gitignore`.
   - If they have none, copy `examples\facts.example.yml` to `me\facts.yml` and fill it in with them from their old resume, following the rules above.
2. Check whether `bin\tectonic.exe` exists. If it does, skip to step 4.
3. Tell the user in one line what is about to happen: "Setting up: installing Python (if missing) and tectonic, a small LaTeX program (about 22 MB, from its official GitHub page). About 5 minutes." Then run:
   `powershell -NoProfile -ExecutionPolicy Bypass -File setup-windows.ps1`
   This session usually runs with permission prompts off (`start.cmd`), so no approval is needed. Install nothing beyond this script (see `AGENTS.md`). If the script says Python can't be seen yet, close agy, then ask the user to double-click `start.cmd` again.
4. Run `py -3 make_resumes.py`. You should see one PDF line and one DOCX line per lane, each PDF "(1 page)". The files are in `me\resumes\`.

## B. Answer the open questions

The questions are in `me/questions.md`. Skip anything listed under "Already answered" or already filled in `me/facts.yml`.

Ask in short rounds of no more than 5 questions. Wait for their answers before you continue.

1. Work history first (dates, full-time or part-time, why a job ended). These matter most.
2. Then licenses, cards and certificates (type, issuer, number, expiry).
3. Then school and the basics every application asks.
4. Last, the lane-specific questions: ask only those for the lanes the user plans to apply in.

If `me/questions.md` is missing, ask what `me/facts.yml` leaves `null`, in the same order.

After each round:

1. Write the answers into `me/facts.yml` in the matching field, with `# user, YYYY-MM-DD` on each changed line.
2. When an answer changes what a resume should say, edit `me/facts.yml` only:
   - License type known → set that key under `credential_labels` to the exact name the user gives (for example, "Florida Certified Electrical Contractor"), without the number.
   - An end date changes → update `end` on that job (`YYYY-MM` or `present`).
   - A job should be labelled → set `schedule_label` (`Seasonal`, `Part-time`). Full-time jobs get no label.
   - A new duty the user describes in their own words → add it to that job's `duties` and their exact words to `duties_original` with `(user, YYYY-MM-DD)`.
3. Move the answered items under "Already answered" in `me/questions.md`.
4. Rebuild (section C). Show them one line per change.

## C. Rebuild

Run `py -3 make_resumes.py` (or double-click `build.cmd`). Check:

- Every PDF says "(1 page)" and nothing says WARNING.
- Open one PDF with the user and ask them to read it once.

Tell them which file to upload for which job: each lane has its own file in `me/resumes/`, named `First-Last-Resume-<Lane>.pdf`. Upload the DOCX only when a site asks for Word.

## D. If something breaks

- `tectonic not found`: run setup (A.3).
- The first build fails with a download error: tectonic downloads LaTeX packages the first time. Check the internet connection and run it again.
- `Missing PyYAML` or `python-docx not installed`: run `py -3 -m pip install --user pyyaml python-docx pypdf`.
- A YAML error after an edit: you broke `me/facts.yml` indentation. Fix it. Text with a colon needs quotes.
