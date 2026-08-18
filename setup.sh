#!/bin/bash
alr toolchain --select gnat_arm_elf
export TOP=`realpath ./`
export PRJ=$TOP/Prj
export TOOLKIT=$PRJ/00_toolkit
export ADL=$TOP/adl
export NANOPBDIR=$TOP/nanopb
export UTILTOP=$PRJ/98_Utils
export DOCTOP=$PRJ/99_doc