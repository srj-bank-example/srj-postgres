#!/bin/sh
set -eu
pgbackrest --stanza=pg --type=full --start-fast backup
pgbackrest --stanza=pg info
