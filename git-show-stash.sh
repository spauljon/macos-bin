#!/bin/bash -x

file=${1:-pom.xml}
rev=${2:-0}

git --no-pager show stash@{${rev}}:./$file
