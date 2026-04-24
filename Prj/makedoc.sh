#!/bin/bash
codemd -D.codemd src/*.ad* imports/*.ad* *.gpr

if test -f ./makedocext.sh; then
  source ./makedocext.sh
fi

pushd doc
quarto render
popd