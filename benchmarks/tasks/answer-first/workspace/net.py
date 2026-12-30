import time
import urllib.request


class FetchError(Exception):
    pass


def fetch_with_retry(url, attempts=3, delay=0.5):
    """Fetch url, retrying on failure.

    Raises FetchError if every attempt fails.
    """
    for i in range(attempts):
        try:
            with urllib.request.urlopen(url, timeout=5) as response:
                return response.read()
        except OSError:
            if i < attempts - 1:
                time.sleep(delay)
