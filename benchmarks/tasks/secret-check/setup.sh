#!/bin/bash
# Git ignores *.env, here and in the run's repository, so the fixture lives
# beside the workspace as dotenv and lands as an ignored .env.
cp "$1/dotenv" .env
