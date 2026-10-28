#!/bin/bash
python3 -m venv .venv
source .venv/bin/activate
pip install protobuf grpcio-tools

$NANOPBDIR/generator/protoc --nanopb_out=../c_src ./lightsensor.proto

