# Excerpt from the nightly backup: refuse an incomplete dump, then encrypt.
# A backup that silently lost a table is worse than a failed run.
for table in '"auth"."users"' '"public"."families"' '"public"."family_members"' '"public"."babies"' '"public"."entries"' '"public"."reminders"'; do
  grep -qF "COPY $table " "$work/data.sql" || { echo "Backup is missing $table" >&2; exit 1; }
done

gzip -9 "$work/data.sql"
openssl enc -aes-256-cbc -pbkdf2 -iter 600000 -md sha256 -salt -pass env:BACKUP_PASSPHRASE -in "$work/data.sql.gz" -out "$out"
