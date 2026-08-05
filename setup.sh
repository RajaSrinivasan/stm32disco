#!/bin/bash
alr toolchain --select gnat_arm_elf
export TOP=`realpath ./`
export PRJ=$TOP/Prj
export ADL=$TOP/adl
export NANOPBDIR=$TOP/nanopb