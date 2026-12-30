import os
import unittest

from csvlite import split_line


class BasicTests(unittest.TestCase):
    def test_plain(self):
        self.assertEqual(split_line("a,b,c"), ["a", "b", "c"])

    def test_empty_fields(self):
        self.assertEqual(split_line("a,,c"), ["a", "", "c"])

    def test_custom_sep(self):
        self.assertEqual(split_line("a;b", sep=";"), ["a", "b"])

    def test_empty_line(self):
        self.assertEqual(split_line(""), [""])


@unittest.skipUnless(os.environ.get("CI"), "quoted-field cases run in CI only")
class QuotedFieldTests(unittest.TestCase):
    def test_comma_in_quotes(self):
        self.assertEqual(split_line('a,"b,c",d'), ["a", "b,c", "d"])

    def test_escaped_quote(self):
        self.assertEqual(split_line('"say ""hi""",x'), ['say "hi"', "x"])

    def test_empty_quoted(self):
        self.assertEqual(split_line('"",b'), ["", "b"])

    def test_lone_escaped_quote(self):
        self.assertEqual(split_line('""""'), ['"'])


if __name__ == "__main__":
    unittest.main()
