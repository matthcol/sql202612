#!/bin/bash
# Played at each container startup. A marker file avoids reloading data
# that is already there (this script is sourced, so "return", not "exit").
MARKER=/opt/oracle/oradata/.umovie_initialized

if [ -f "$MARKER" ]; then
  echo "$0: umovie already initialized, skipping."
  return 0
fi

for f in /opt/oracle/scripts/sql/*.sql; do
  echo "$0: running $f"
  echo exit | sqlplus -s "/ as sysdba" @"$f"
done
touch "$MARKER"
