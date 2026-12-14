"""Build the resumes from me/facts.yml.

  PDF : facts.yml -> me/resumes/tex/*.tex -> tectonic -> me/resumes/*.pdf
  DOCX: facts.yml -> me/resumes/*.docx (needs python-docx; skipped if missing)

Run:  py -3 make_resumes.py [path/to/facts.yml]   (Windows; or double-click build.cmd)
      python3 make_resumes.py      (Mac/Linux)
Setup once on Windows: setup-windows.ps1 (installs tectonic, Python packages).
"""
import os, re, shutil, subprocess, sys
from pathlib import Path

try:
    import yaml
except ImportError:
    sys.exit("Missing PyYAML. Run setup-windows.ps1, or: py -3 -m pip install --user pyyaml python-docx pypdf")

KIT = Path(__file__).resolve().parent
FACTS = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else KIT / "me" / "facts.yml"
if not FACTS.exists():
    sys.exit(f"No facts file at {FACTS}. Copy examples/facts.example.yml to me/facts.yml first.")
OUT = FACTS.parent / "resumes"
F = yaml.safe_load(FACTS.read_text(encoding="utf-8"))
JOBS = {j["id"]: j for j in F["jobs"]}
MON = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()
CRED = F.get("credential_labels") or {}


def fmt(d):
    """YYYY-MM / YYYY / present -> 'Mon YYYY' / 'YYYY' / 'Present'; blank stays blank."""
    if d is None or str(d).strip() == "":
        return ""
    s = str(d).strip()
    if s.lower() == "present":
        return "Present"
    if re.fullmatch(r"\d{4}", s):
        return s
    m = re.match(r"^(\d{4})-(\d{1,2})", s)
    if m and 1 <= int(m.group(2)) <= 12:
        return f"{MON[int(m.group(2)) - 1]} {m.group(1)}"
    return s


def dates(j):
    start, end = fmt(j.get("start")), fmt(j.get("end"))
    span = f"{start} – {end}" if start and end else (start or end)
    label_txt = f" ({j['schedule_label']})" if j.get("schedule_label") else ""
    return f"{span}{label_txt}".strip()


def employer(j):
    emp = j.get("employer")
    return "" if not emp or emp == "Self-employed" else f" | {emp}"


def clean(text):
    return "" if text is None else " ".join(str(text).split())


def safe_name(s):
    return re.sub(r"[^A-Za-z0-9._-]+", "-", str(s)).strip("-")


def label(key):
    if key not in CRED:
        sys.exit(f"facts.yml: add '{key}' under credential_labels (the wording to print).")
    return CRED[key]


def lane_sections(L):
    """Shared content model for both renderers: list of (heading, kind, items)."""
    secs = [("Professional Summary", "para", clean(L["summary"])),
            ("Core Skills", "para", " | ".join(L.get("skills") or [])),
            (L["experience_heading"], "jobs", [JOBS[j] for j in L["jobs"]])]
    if L.get("additional_jobs"):
        secs.append((L["additional_heading"], "jobs", [JOBS[j] for j in L["additional_jobs"]]))
    if L.get("credentials"):
        secs.append((L["credentials_heading"], "bullets", [label(k) for k in L["credentials"]]))
    secs.append(("Education", "bullets", [label(k) for k in (L.get("education") or [])]))
    secs.append(("Languages", "para",
                 ", ".join(f"{x['language']} ({x['level'].lower()})" for x in (F.get("languages") or []))))
    return secs


# ---------------- LaTeX ----------------
TEX_ESC = {"\\": r"\textbackslash{}", "&": r"\&", "%": r"\%", "$": r"\$", "#": r"\#",
           "_": r"\_", "{": r"\{", "}": r"\}", "~": r"\textasciitilde{}", "^": r"\textasciicircum{}"}


def esc(s):
    return "".join(TEX_ESC.get(ch, ch) for ch in str(s))


def render_tex(L):
    c = F["contact"]
    b = [rf"{{\fontsize{{20}}{{24}}\selectfont\bfseries {esc(c['full_name'])}}}\par\vspace{{2pt}}",
         rf"{{\large\bfseries\color[gray]{{0.3}} {esc(L['headline'])}}}\par\vspace{{2pt}}",
         rf"{esc(c['city'])}, {esc(c['state'])} {esc(c['zip'])} | {esc(c['phone'])} | "
         rf"{esc(c['email'])}\par"]
    for head, kind, items in lane_sections(L):
        b.append(rf"\section*{{{esc(head)}}}")
        if kind == "para":
            b.append(esc(items) + r"\par")
        elif kind == "bullets":
            if items:
                b.append(r"\begin{itemize}" + "".join(rf"\item {esc(i)}" for i in items) + r"\end{itemize}")
        else:
            for j in items:
                b.append(rf"\job{{{esc(j.get('title') or '')}}}{{{esc(employer(j))}}}{{{esc(dates(j))}}}")
                duties = j.get("duties") or []
                if duties:
                    b.append(r"\begin{itemize}" + "".join(rf"\item {esc(d)}" for d in duties) + r"\end{itemize}")
    tpl = (KIT / "templates" / "resume.tex").read_text(encoding="utf-8")
    return (tpl.replace("%%BODY%%", "\n".join(b))
               .replace("%%NAME%%", esc(c["full_name"]))
               .replace("%%TITLE%%", esc(f"{c['full_name']} Resume - {L['headline']}")))


def find_tectonic():
    for p in (KIT / "bin" / "tectonic.exe", KIT / "bin" / "tectonic"):
        if p.exists():
            return str(p)
    return shutil.which("tectonic")


def page_count(pdf):
    try:
        from pypdf import PdfReader
        return len(PdfReader(str(pdf)).pages)
    except ImportError:
        return None


# ---------------- DOCX ----------------
def render_docx(L, path):
    from docx import Document
    from docx.shared import Pt, Inches, RGBColor
    from docx.enum.text import WD_TAB_ALIGNMENT
    from docx.oxml.ns import qn
    from docx.oxml import OxmlElement

    doc = Document()
    st = doc.styles["Normal"]; st.font.name = "Calibri"; st.font.size = Pt(10.5)
    st.element.rPr.rFonts.set(qn("w:eastAsia"), "Calibri")
    st.paragraph_format.space_after = Pt(0); st.paragraph_format.line_spacing = 1.08
    lb = doc.styles["List Bullet"]; lb.font.name = "Calibri"; lb.font.size = Pt(10.5)
    lb.paragraph_format.space_after = Pt(1)
    sec = doc.sections[0]
    sec.top_margin = sec.bottom_margin = Inches(0.6)
    sec.left_margin = sec.right_margin = Inches(0.75)
    width = sec.page_width - sec.left_margin - sec.right_margin

    def heading(text):
        p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(9); p.paragraph_format.space_after = Pt(3)
        r = p.add_run(text.upper()); r.bold = True; r.font.size = Pt(11)
        pPr = p._p.get_or_add_pPr(); bd = OxmlElement("w:pBdr"); e = OxmlElement("w:bottom")
        for k, v in (("val", "single"), ("sz", "6"), ("space", "1"), ("color", "444444")):
            e.set(qn("w:" + k), v)
        bd.append(e); pPr.append(bd)

    c = F["contact"]
    r = doc.add_paragraph().add_run(c["full_name"]); r.bold = True; r.font.size = Pt(18)
    r = doc.add_paragraph().add_run(L["headline"]); r.bold = True; r.font.size = Pt(11.5)
    r.font.color.rgb = RGBColor(0x44, 0x44, 0x44)
    doc.add_paragraph(f"{c['city']}, {c['state']} {c['zip']} | {c['phone']} | {c['email']}")
    for head, kind, items in lane_sections(L):
        heading(head)
        if kind == "para":
            doc.add_paragraph(items)
        elif kind == "bullets":
            for i in items:
                doc.add_paragraph(i, style="List Bullet")
        else:
            for j in items:
                p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(5)
                p.paragraph_format.tab_stops.add_tab_stop(width, WD_TAB_ALIGNMENT.RIGHT)
                p.add_run(j.get("title") or "").bold = True
                p.add_run(f"{employer(j)}\t{dates(j)}")
                for d in (j.get("duties") or []):
                    doc.add_paragraph(d, style="List Bullet")
    cp = doc.core_properties; cp.author = c["full_name"]; cp.title = f"{c['full_name']} Resume - {L['headline']}"
    doc.save(str(path))


def main():
    tex_dir = OUT / "tex"; tex_dir.mkdir(parents=True, exist_ok=True)
    tectonic = find_tectonic()
    try:
        import docx  # noqa: F401
        have_docx = True
    except ImportError:
        have_docx = False
    problems = []
    for key, L in F["lanes"].items():
        c = F["contact"]
        file_label = L.get("file_label") or key.replace("_", "-").title()
        base = safe_name(f"{c['first_name']}-{c['last_name']}-Resume-{file_label}")
        tex = tex_dir / f"{base}.tex"
        tex.write_text(render_tex(L), encoding="utf-8")
        if tectonic:
            r = subprocess.run([tectonic, "--chatter", "minimal", "--outdir", str(OUT), str(tex)],
                               capture_output=True, text=True, encoding="utf-8", errors="replace")
            if r.returncode:
                problems.append(f"{base}.pdf failed:\n{r.stderr[-1500:]}")
            else:
                n = page_count(OUT / f"{base}.pdf")
                print(f"PDF  {base}.pdf" + (f"  ({n} page{'s' if n != 1 else ''})" if n else ""))
                if n and n > 1:
                    problems.append(f"{base}.pdf runs to {n} pages; trim wording, never facts.")
        if have_docx:
            render_docx(L, OUT / f"{base}.docx"); print(f"DOCX {base}.docx")
    if not tectonic:
        problems.append("tectonic not found: run setup-windows.ps1 (PDFs skipped; .tex files written).")
    if not have_docx:
        problems.append("python-docx not installed: DOCX skipped (py -3 -m pip install --user python-docx).")
    for p in problems:
        print("WARNING:", p)
    sys.exit(1 if any("failed" in p for p in problems) else 0)


if __name__ == "__main__":
    main()
