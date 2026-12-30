def read_rows(path):
    with open(path) as f:
        return [line.rstrip("\n").split(",") for line in f]
