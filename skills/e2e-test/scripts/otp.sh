#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
usage:
  otp.sh hash <bcrypt|argon2id|sha256|sha1|md5|plain> <value>
  otp.sh set --db '<client command>' --table T --column C --where '<sql>' --algo A --value V [--id-column id] [--backup <file>]
  otp.sh restore --db '<client command>' --table T --column C --backup <file> [--id-column id]

<client command> reads SQL on stdin, e.g. sqlite3 /tmp/x.db, mysql -N -B appdb, psql -At "$DATABASE_URL"
USAGE
  exit 64
}

die() {
  echo "otp.sh: $*" >&2
  exit 1
}

need() {
  command -v "$1" >/dev/null 2>&1 || die "missing tool: $1"
}

hash_value() {
  local algo=$1 value=$2 php_algo=PASSWORD_BCRYPT pymod=bcrypt
  case "$algo" in
    bcrypt | argon2id)
      if [ "$algo" = argon2id ]; then
        php_algo=PASSWORD_ARGON2ID
        pymod=argon2
      fi
      if command -v php >/dev/null 2>&1; then
        OTP_VALUE=$value php -r "echo password_hash(getenv('OTP_VALUE'), $php_algo);"
      elif command -v python3 >/dev/null 2>&1 && python3 -c "import $pymod" 2>/dev/null; then
        OTP_VALUE=$value ALGO=$algo python3 -c '
import os
v = os.environ["OTP_VALUE"].encode()
if os.environ["ALGO"] == "bcrypt":
    import bcrypt
    print(bcrypt.hashpw(v, bcrypt.gensalt(10)).decode(), end="")
else:
    import argon2
    print(argon2.PasswordHasher(type=argon2.Type.ID).hash(v.decode()), end="")
'
      elif [ "$algo" = bcrypt ] && command -v htpasswd >/dev/null 2>&1; then
        htpasswd -bnBC 10 "" "$value" | tr -d ':\n'
      else
        die "cannot hash $algo: need php, or python3 with the $pymod module$([ "$algo" = bcrypt ] && echo ', or htpasswd')"
      fi
      ;;
    sha256)
      need sha256sum
      printf '%s' "$value" | sha256sum | cut -d' ' -f1 | tr -d '\n'
      ;;
    sha1)
      need sha1sum
      printf '%s' "$value" | sha1sum | cut -d' ' -f1 | tr -d '\n'
      ;;
    md5)
      need md5sum
      printf '%s' "$value" | md5sum | cut -d' ' -f1 | tr -d '\n'
      ;;
    plain) printf '%s' "$value" ;;
    *) die "unknown algo: $algo" ;;
  esac
}

sql() {
  bash -c "$DB"
}

ident() {
  [[ "$2" =~ ^[A-Za-z_][A-Za-z0-9_.]*$ ]] || die "invalid $1: $2"
}

escape() {
  printf '%s' "${1//\'/\'\'}"
}

parse() {
  DB='' TABLE='' COLUMN='' WHERE='' ALGO='' VALUE='' IDCOL=id BACKUP='' HAS_VALUE=0
  while [ $# -gt 0 ]; do
    [ $# -ge 2 ] || usage
    case "$1" in
      --db) DB=$2 ;;
      --table) TABLE=$2 ;;
      --column) COLUMN=$2 ;;
      --where) WHERE=$2 ;;
      --algo) ALGO=$2 ;;
      --value)
        VALUE=$2
        HAS_VALUE=1
        ;;
      --id-column) IDCOL=$2 ;;
      --backup) BACKUP=$2 ;;
      *) usage ;;
    esac
    shift 2
  done
  [ -n "$DB" ] || die "--db is required"
  [ -n "$TABLE" ] || die "--table is required"
  [ -n "$COLUMN" ] || die "--column is required"
  ident table "$TABLE"
  ident column "$COLUMN"
  ident id-column "$IDCOL"
}

apply() {
  local id=$1 newvalue=$2 eid got
  eid=$(escape "$id")
  printf "UPDATE %s SET %s = '%s' WHERE %s = '%s';\n" "$TABLE" "$COLUMN" "$(escape "$newvalue")" "$IDCOL" "$eid" | sql >/dev/null
  got=$(printf "SELECT LENGTH(%s) FROM %s WHERE %s = '%s';\n" "$COLUMN" "$TABLE" "$IDCOL" "$eid" | sql | tr -d '[:space:]')
  LEN=${#newvalue}
  if [ "$got" != "$LEN" ]; then
    echo "otp.sh: length mismatch: wrote $LEN, database has ${got:-none}" >&2
    exit 1
  fi
}

cmd_set() {
  parse "$@"
  [ -n "$WHERE" ] || die "--where is required"
  [ -n "$ALGO" ] || die "--algo is required"
  [ "$HAS_VALUE" = 1 ] || die "--value is required"
  local id hashed old
  id=$(printf 'SELECT id FROM (SELECT %s AS id FROM %s WHERE %s ORDER BY %s DESC LIMIT 1) AS newest;\n' "$IDCOL" "$TABLE" "$WHERE" "$IDCOL" | sql | head -n1 | tr -d '\r')
  [ -n "$id" ] || die "no row matched in $TABLE"
  hashed=$(hash_value "$ALGO" "$VALUE")
  if [ -n "$BACKUP" ]; then
    [ ! -e "$BACKUP" ] || die "backup file already exists: $BACKUP"
    old=$(printf "SELECT %s FROM %s WHERE %s = '%s';\n" "$COLUMN" "$TABLE" "$IDCOL" "$(escape "$id")" | sql)
    (
      umask 077
      set -o noclobber
      printf '%s\n%s\n' "$id" "$old" >"$BACKUP"
    )
  fi
  apply "$id" "$hashed"
  echo "set $TABLE.$COLUMN on row $id, length $LEN ok"
}

cmd_restore() {
  parse "$@"
  [ -n "$BACKUP" ] || die "--backup is required"
  [ -r "$BACKUP" ] || die "cannot read backup: $BACKUP"
  local id old
  id=$(sed -n 1p "$BACKUP")
  old=$(sed -n '2,$p' "$BACKUP")
  [ -n "$id" ] || die "backup file has no row id"
  apply "$id" "$old"
  echo "restored $TABLE.$COLUMN on row $id"
}

[ $# -ge 1 ] || usage
sub=$1
shift
case "$sub" in
  hash)
    [ $# -eq 2 ] || usage
    hash_value "$1" "$2"
    echo
    ;;
  set) cmd_set "$@" ;;
  restore) cmd_restore "$@" ;;
  *) usage ;;
esac
