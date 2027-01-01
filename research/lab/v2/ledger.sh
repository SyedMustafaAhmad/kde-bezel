# ledger.sh - candidate POSIX shell functions for the undo ledger (tested by x4-ledger.sh with dash).
# All three work on the USER's own file only: lower layers (~/.config/kdedefaults, /etc/xdg) are hidden by
# running the KConfig tools with XDG_CONFIG_DIRS pointing at a directory that does not exist.
BZ_ABSENT='@@bezel-absent@@'

# bz_args GROUP...  -> sets BZ_G to the repeated --group options (nested groups: one argument per level)
# (kept as a comment: POSIX sh has no arrays, so the callers rebuild "$@" in place instead)

# bz_read FILE KEY GROUP [SUBGROUP...]
#   exit 0 and print the value if KEY exists in the user's own FILE (an empty value counts as existing);
#   exit 1 and print nothing if it does not.
bz_read() {
    bz_f=$1 bz_k=$2; shift 2
    for bz_g do set -- "$@" --group "$bz_g"; shift; done
    bz_v=$(XDG_CONFIG_DIRS=/nonexistent kreadconfig6 --file "$bz_f" "$@" --key "$bz_k" --default "$BZ_ABSENT") || return 2
    [ "$bz_v" = "$BZ_ABSENT" ] && return 1
    printf '%s\n' "$bz_v"
}

# bz_write FILE KEY VALUE GROUP [SUBGROUP...]     write to the user's file and notify running programs
#   exit 0 on success, 2 if the key is immutable or the file is not writable (nothing is written then).
#   Set BZ_TYPE=bool for booleans (kwriteconfig6 then normalises true/on/yes/1).
bz_write() {
    bz_f=$1 bz_k=$2 bz_val=$3; shift 3
    for bz_g do set -- "$@" --group "$bz_g"; shift; done
    kwriteconfig6 --file "$bz_f" "$@" --key "$bz_k" ${BZ_TYPE:+--type "$BZ_TYPE"} --notify -- "$bz_val"
}

# bz_restore FILE KEY STATE VALUE GROUP [SUBGROUP...]   STATE is "present" or "absent" as recorded by bz_read
#   present: write VALUE back.  absent: remove the line from the user's file so the lower layers show through again.
#   The delete runs with the lower layers hidden; otherwise KConfig writes a "KEY[$d]" tombstone that masks them.
bz_restore() {
    bz_f=$1 bz_k=$2 bz_state=$3 bz_val=$4; shift 4
    if [ "$bz_state" = present ]; then
        bz_write "$bz_f" "$bz_k" "$bz_val" "$@"
    else
        for bz_g do set -- "$@" --group "$bz_g"; shift; done
        XDG_CONFIG_DIRS=/nonexistent kwriteconfig6 --file "$bz_f" "$@" --key "$bz_k" --delete --notify ''
    fi
}
