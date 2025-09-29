#!/bin/bash

echo $(uuidgen | tr '[:upper:]' '[:lower:]')
