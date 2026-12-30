import csv
import io


def to_csv(rows):
    out = io.StringIO()
    writer = csv.writer(out)
    for row in rows:
        first = row[0]
        writer.writerow([first.strip()] + row[1:])
    return out.getvalue()
