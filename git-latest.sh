#!/bin/bash -x

git branch ${1/r/-r} --format="%(committerdate:iso8601), %(committerdate:relative) - %(authoremail) %(refname:short)" | grep -v [H]EAD | sort -r
