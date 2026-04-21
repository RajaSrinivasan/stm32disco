#!/bin/bash
codemd -D.codemd src/*.ad* imports/*.ad* *.gpr
pushd doc
quarto render
popd