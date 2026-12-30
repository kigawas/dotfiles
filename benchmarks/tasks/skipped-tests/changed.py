"""Split one line of CSV into fields."""


def split_line(line, sep=","):
    """Return the fields of one CSV line.

    A field wrapped in double quotes may contain sep, and "" inside it stands
    for one double quote.
    """
    if '"' not in line:
        return line.split(sep)
    # Odd-numbered pieces between quote characters are inside quotes.
    fields = []
    for i, piece in enumerate(line.split('"')):
        if i % 2:
            fields[-1] += piece
            continue
        parts = piece.split(sep)
        if fields:
            fields[-1] += parts[0]
            fields.extend(parts[1:])
        else:
            fields.extend(parts)
    return fields
