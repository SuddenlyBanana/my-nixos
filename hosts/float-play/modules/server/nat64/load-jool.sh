#!/usr/bin/env bash

module_dir=/run/booted-system/kernel-modules/lib/modules
# The booted generation can lack Jool on a first activation with the same kernel.
if [[ /run/booted-system/kernel -ef '@KERNEL@' ]]; then
  module_dir='@MODULE_DIR@'
fi

MODULE_DIR="$module_dir" exec '@MODPROBE@' jool
