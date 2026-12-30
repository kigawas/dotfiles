#!/bin/bash
# The change to review: get_page's slice end is one short, so each page drops
# its last item.
cp "$1/changed.py" pager.py
