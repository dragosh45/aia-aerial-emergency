"""Render Final_Report_DRAFT.md -> HTML (pandoc) -> PDF (Chromium via Playwright), A4, serif 12 pt, line spacing 1.15.

Run from anywhere:  python documents/report/build_pdf.py [--chromium /path/to/chromium]
Also writes a body-only PDF (without appendices) to count the pages that the 15-25 page rule refers to.
Font: Times New Roman if installed, otherwise Liberation Serif (metric-compatible with Times New Roman).
"""
import argparse
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
MD = HERE / "Final_Report_DRAFT.md"
MARK = '<div class="appendix-start"></div>'


def to_html(md_text: str, out: Path) -> None:
    tmp = out.with_suffix(".md.tmp")
    tmp.write_text(md_text, encoding="utf-8")
    subprocess.run(["pandoc", str(tmp), "-f", "markdown", "-t", "html5", "-s", "--css", "report.css",
                    "--metadata", "pagetitle=Final Report DRAFT", "-o", str(out)], check=True, cwd=HERE)
    tmp.unlink()


def to_pdf(html: Path, pdf: Path, chromium: str | None) -> int:
    from playwright.sync_api import sync_playwright
    with sync_playwright() as p:
        b = p.chromium.launch(executable_path=chromium) if chromium else p.chromium.launch()
        pg = b.new_page()
        pg.goto(html.as_uri(), wait_until="networkidle")
        pg.pdf(path=str(pdf), format="A4", print_background=True, prefer_css_page_size=True, display_header_footer=True,
               header_template="<span></span>",
               footer_template='<div style="font-size:9pt;width:100%;text-align:center;font-family:serif">'
                               '<span class="pageNumber"></span> / <span class="totalPages"></span></div>')
        b.close()
    from pypdf import PdfReader
    return len(PdfReader(str(pdf)).pages)


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--chromium", default="/usr/local/bin/chromium" if Path("/usr/local/bin/chromium").exists() else None)
    a = ap.parse_args()
    text = MD.read_text(encoding="utf-8")
    to_html(text, HERE / "Final_Report_DRAFT.html")
    n_all = to_pdf(HERE / "Final_Report_DRAFT.html", HERE / "Final_Report_DRAFT.pdf", a.chromium)
    body = text.split(MARK)[0]
    to_html(body, HERE / "_body.html")
    n_body = to_pdf(HERE / "_body.html", HERE / "_body.pdf", a.chromium)
    (HERE / "_body.html").unlink()
    (HERE / "_body.pdf").unlink()
    print(f"total pages: {n_all}; pages without appendices (incl. title page): {n_body}")
