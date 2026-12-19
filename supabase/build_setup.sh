#!/usr/bin/env bash
cd "$(dirname "$0")/.."
{ echo "-- Waseelah: complete backend setup (migrations + seed). Paste into the Supabase SQL editor and run ONCE."; for f in supabase/migrations/*.sql supabase/seed.sql; do echo; echo "-- ======== $f ========"; cat "$f"; done; } > supabase/setup_all.sql
