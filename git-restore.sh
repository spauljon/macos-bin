#!/bin/bash -x

git restore --progress ${1/-s/--staged} "${@:2}"
