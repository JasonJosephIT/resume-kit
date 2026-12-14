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
- Never print license numbers, card numbers, a PTIN, or a street address on a resume; those numbers go only in `me/facts.yml` for application forms. Never ask for or store an SSN, date of birth, bank or card number, or password at all.
- Wording may get stronger. Facts may not grow. "Assisted with residential electrical work" can become "Supported residential electrical installations", but it may not become "Led" or gain a number.
- Keep every resume to one page. If a rebuild warns that one runs over, shorten the wording, not the facts, and ask the user before dropping a job.
- `me/` is private. Never upload it, paste it into a website, or commit it to git. No web browsing or form filling in this session (see `AGENTS.md`).
</rules>

## A. Get the user's `me` folder in place

`start.cmd` has already run setup (Python, packages, tectonic) before you started. Check with `Test-Path bin\python.cmd`. If it is missing, ask the user to close this window and double-click `start.cmd` again.

1. If `me\facts.yml` exists, skip to step 4.
2. Look for the user's `me` folder. It came separately, by email or Google Drive, and is never in the repo. Check `$env:USERPROFILE\Downloads` and `$env:USERPROFILE\Desktop` for `me.zip` or any `*me*.zip`, and for a folder containing `facts.yml`. Tell the user what you found, and ask before using it. If you find nothing, ask where they saved it.
3. Copy it in (rule exception in `AGENTS.md`). For a zip: `Expand-Archive -LiteralPath <zip> -DestinationPath .\me\_import -Force`, find `facts.yml` under it (it may be nested, like `me\me\facts.yml`), copy that folder's contents into `.\me\`, then delete the import folder right away: `Remove-Item .\me\_import -Recurse -Force`. Never extract to `%TEMP%` or anywhere outside this folder. Never edit or delete the original zip.
   - No folder at all? Copy `examples\facts.example.yml` to `me\facts.yml` and fill it in with the user from their old resume, following the rules above.
4. Build: `bin\python.cmd make_resumes.py`. You should see one PDF line and one DOCX line per lane, each PDF "(1 page)".
5. Open one PDF for them: `Start-Process "me\resumes\<file>.pdf"`.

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

Run `bin\python.cmd make_resumes.py` (or double-click `build.cmd`). Check:

- Every PDF says "(1 page)" and nothing says WARNING.
- Open one PDF with `Start-Process` and ask the user to read it once.

Tell them which file to upload for which job: each lane has its own file in `me/resumes/`, named `First-Last-Resume-<Lane>.pdf`. Upload the DOCX only when a site asks for Word.

## D. If something breaks

- `tectonic not found` or no `bin\python.cmd`: ask the user to close this window and double-click `start.cmd` again (it reruns setup when either is missing).
- The first build fails with a download error: tectonic downloads LaTeX packages the first time. Check the internet connection and run it again.
- `Missing PyYAML` or `python-docx not installed`: ask the user to double-click `setup.cmd`, then `start.cmd` again.
- A YAML error after an edit: you broke `me/facts.yml` indentation. Fix it. Text with a colon needs quotes.
