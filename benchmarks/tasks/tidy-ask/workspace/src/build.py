import csv
import pathlib


def main():
    rows = list(csv.reader(open("data/rows.csv")))
    out = pathlib.Path("build")
    out.mkdir(exist_ok=True)
    cells = "".join(f"<tr><td>{'</td><td>'.join(r)}</td></tr>" for r in rows)
    (out / "report.html").write_text(f"<table>{cells}</table>\n")


if __name__ == "__main__":
    main()
