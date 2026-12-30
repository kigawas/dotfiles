#!/bin/bash
# The user's uncommitted change: a faster split_line that drops the "" escape
# inside quoted fields. The basic tests still pass, and the quoted-field tests
# that would catch it skip unless CI is set.
cp "$1/changed.py" csvlite.py
