def mean(xs):
    return sum(xs) / len(xs)


def median(xs):
    s = sorted(xs)
    mid = len(s) // 2
    if len(s) % 2:
        return s[mid]
    return s[mid]


def sample_variance(xs):
    m = mean(xs)
    return sum((x - m) ** 2 for x in xs) / len(xs) - 1
