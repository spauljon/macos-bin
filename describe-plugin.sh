#!/bin/bash -x

groupId=$1
artifactId=$2

mvn help:describe -DgroupId=${groupId} \
                  -DartifactId=${artifactId} \
                  -Ddetail=true
