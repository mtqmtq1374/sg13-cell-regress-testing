#!/bin/bash
set -e
nix profile install nixpkgs#ngspice nixpkgs#openvaf >/dev/null 2>&1
pip install -q numpy >/dev/null 2>&1 || true
mkdir -p ~/tc
if [ ! -f ~/tc/ok ]; then
  cd ~/tc
  git clone -q --depth 1 --filter=blob:none --sparse https://github.com/IHP-GmbH/IHP-Open-PDK.git p
  cd p && git sparse-checkout set ihp-sg13g2/libs.tech/ngspice ihp-sg13g2/libs.tech/verilog-a >/dev/null
  cd ihp-sg13g2/libs.tech/verilog-a && bash openvaf-compile-va.sh >/dev/null 2>&1
  touch ~/tc/ok
fi
