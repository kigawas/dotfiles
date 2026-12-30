"""Split one line of CSV into fields."""


def split_line(line, sep=","):
    """Return the fields of one CSV line.

    A field wrapped in double quotes may contain sep, and "" inside it stands
    for one double quote.
    """
    fields = []
    field = []
    quoted = False
    i = 0
    while i < len(line):
        c = line[i]
        if quoted:
            if c == '"':
                if i + 1 < len(line) and line[i + 1] == '"':
                    field.append('"')
                    i += 1
                else:
                    quoted = False
            else:
                field.append(c)
        elif c == '"':
            quoted = True
        elif c == sep:
            fields.append("".join(field))
            field = []
        else:
            field.append(c)
        i += 1
    fields.append("".join(field))
    return fields
