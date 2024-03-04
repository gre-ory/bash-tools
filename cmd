#!/bin/bash

awk -v cmd="${1}" '{ c=cmd;gsub(/{}/,$0,c); print c }' | bash
