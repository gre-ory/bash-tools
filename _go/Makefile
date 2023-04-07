MODULE=github.com/gvaligiani/bash

CMD_CSV=${MODULE}/cmd/csv

.PHONY:	all build test install run

all: get install

build:
	CGO_ENABLED=0 GOOS=linux go build -o ../csv ${CMD_CSV}
