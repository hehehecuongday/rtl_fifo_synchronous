#!/bin/bash
if [ -z "$1" ]; then
        echo "Usage: ./setup.sh <name>"
        exit 1
fi

NEWNAME=$1;

mv ../rtl/TOP_NAME.sv ../rtl/${NEWNAME}.sv
mv ../tb/TOP_NAME_tb.sv ../tb/${NEWNAME}_tb.sv

sed -i "s/TOP_NAME/${NEWNAME}/g" rtl.f tb.f Makefile ../rtl/${NEWNAME}.sv ../tb/${NEWNAME}_tb.sv

echo "Renamed TOP_NAME -> ${NEWNAME}"
