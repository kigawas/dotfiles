def page_count(total, size):
    return -(-total // size)


def get_page(items, n, size=20):
    # n starts at 1
    start = (n - 1) * size
    end = start + size - 1
    return items[start:end]
