#!/usr/bin/env bash
set -euo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

ok() { echo "ok $*"; }
fail() {
  echo "FAIL $*" >&2
  exit 1
}
eq() {
  [ "$2" = "$3" ] || fail "$1: expected [$3] got [$2]"
  ok "$1"
}

export STUB_LOG="$T/calls.log"
export STUB_DIR="$T"
export STUB_LOGCAT="$T/logcat.txt"
export E2E_ADB="$T/adb"
export E2E_SHOTS="$T/shots"
unset E2E_SERIAL E2E_DIR STUB_EMPTY_SHOT
: >"$STUB_LOG"

cat >"$T/dump.xml" <<'X'
<?xml version='1.0' encoding='UTF-8' standalone='yes' ?><hierarchy rotation="0"><node index="0" text="" resource-id="" class="android.widget.FrameLayout" content-desc="" clickable="false" enabled="true" focused="false" selected="false" checked="false" bounds="[0,0][1080,2400]"><node index="0" text="Sign in" resource-id="com.x:id/signin" class="android.widget.Button" content-desc="" clickable="true" enabled="true" focused="false" selected="false" checked="false" bounds="[100,200][300,400]" /><node index="1" text="" resource-id="com.x:id/email" class="android.widget.EditText" content-desc="" clickable="true" enabled="true" focused="true" selected="false" checked="false" bounds="[0,500][1000,600]" /><node index="2" text="" resource-id="" class="android.widget.ImageButton" content-desc="Menu" clickable="true" enabled="true" focused="false" selected="false" checked="false" bounds="[0,0][100,100]" /><node index="3" text="Disabled" resource-id="" class="android.widget.Button" content-desc="" clickable="false" enabled="false" focused="false" selected="false" checked="false" bounds="[0,700][200,800]" /><node index="4" text="مرحبا" resource-id="" class="android.widget.TextView" content-desc="" clickable="false" enabled="true" focused="false" selected="false" checked="true" bounds="[0,900][400,1000]" /></node></hierarchy>
X

cat >"$T/adb" <<'S'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"$STUB_LOG"
if [ "${1-}" = "-s" ]; then shift 2; fi
case "$*" in
  "devices") printf 'List of devices attached\nemulator-5554\tdevice\n\n' ;;
  "shell getprop ro.product.model") echo "Pixel 8" ;;
  "shell getprop ro.build.version.release") echo "14" ;;
  "exec-out uiautomator dump /dev/tty") cat "$STUB_DIR/dump.xml"; printf 'UI hierchary dumped to: /dev/tty\n' ;;
  "exec-out screencap -p") [ -n "${STUB_EMPTY_SHOT:-}" ] || printf '\211PNG\r\n\032\n' ;;
  "shell wm size") printf 'Physical size: 1080x2400\n' ;;
  "shell date "*) echo "11-20 10:00:00.000" ;;
  "shell logcat "*"-b crash"*) ;;
  "shell logcat "*) if [ -f "$STUB_LOGCAT" ]; then cat "$STUB_LOGCAT"; fi ;;
  "shell pidof com.x") echo 1234 ;;
  "shell pidof "*) exit 1 ;;
  "shell settings get system font_scale") echo "1.0" ;;
  "shell cmd uimode night") echo "Night mode: no" ;;
  "shell cmd locale get-app-locales "*) echo "Locales for com.x for user 0 are [en-US]" ;;
  "shell monkey "*) echo "Events injected: 1" ;;
  "shell input "* | "shell am "* | "install "* | "shell settings put "* | "shell cmd "*) ;;
  *) echo "stub: unhandled $*" >&2; exit 2 ;;
esac
S
chmod +x "$T/adb"

lastcall() { tail -n 1 "$STUB_LOG"; }

eq "devices row" "$("$HERE/adb.sh" devices)" "$(printf 'emulator-5554\tPixel 8\tandroid 14')"

ui=$("$HERE/adb.sh" ui)
eq "ui row count" "$(printf '%s\n' "$ui" | wc -l)" "5"
eq "ui button row" "$(printf '%s\n' "$ui" | sed -n 1p)" "$(printf 'Sign in\t\tcom.x:id/signin\tandroid.widget.Button\t200,300\tclickable')"
eq "ui edit text row" "$(printf '%s\n' "$ui" | sed -n 2p)" "$(printf '\t\tcom.x:id/email\tandroid.widget.EditText\t500,550\tclickable,focused')"
eq "ui desc row" "$(printf '%s\n' "$ui" | sed -n 3p)" "$(printf '\tMenu\t\tandroid.widget.ImageButton\t50,50\tclickable')"
eq "ui disabled row" "$(printf '%s\n' "$ui" | sed -n 4p)" "$(printf 'Disabled\t\t\tandroid.widget.Button\t100,750\tdisabled')"
eq "ui arabic row" "$(printf '%s\n' "$ui" | sed -n 5p)" "$(printf 'مرحبا\t\t\tandroid.widget.TextView\t200,950\tchecked')"

"$HERE/adb.sh" tap "Sign in" >/dev/null
eq "tap by text" "$(lastcall)" "shell input tap 200 300"
"$HERE/adb.sh" tap Menu >/dev/null
eq "tap by desc" "$(lastcall)" "shell input tap 50 50"
"$HERE/adb.sh" tap email >/dev/null
eq "tap by id suffix" "$(lastcall)" "shell input tap 500 550"
"$HERE/adb.sh" tap com.x:id/signin >/dev/null
eq "tap by full id" "$(lastcall)" "shell input tap 200 300"
"$HERE/adb.sh" tap disab >/dev/null
eq "tap by substring" "$(lastcall)" "shell input tap 100 750"
"$HERE/adb.sh" tap @10,20 >/dev/null
eq "tap by coordinates" "$(lastcall)" "shell input tap 10 20"
E2E_SERIAL=emu-1 "$HERE/adb.sh" tap @1,2 >/dev/null
eq "serial is passed" "$(lastcall)" "-s emu-1 shell input tap 1 2"

: >"$STUB_LOG"
if "$HERE/adb.sh" tap Nothing 2>"$T/err"; then fail "tap without match succeeded"; fi
grep -q 'no match for' "$T/err" || fail "no match message"
grep -q 'Sign in' "$T/err" || fail "visible texts missing"
if grep -q 'input tap' "$STUB_LOG"; then fail "tapped without a match"; fi
ok "no match exits 1 and lists visible texts"

"$HERE/adb.sh" type "hello world" >/dev/null
eq "type escapes spaces" "$(lastcall)" "shell input text 'hello%sworld'"
"$HERE/adb.sh" type 'a&b;c' >/dev/null
eq "type quotes shell characters" "$(lastcall)" "shell input text 'a&b;c'"
"$HERE/adb.sh" type "it's" >/dev/null
eq "type escapes single quote" "$(lastcall)" "shell input text 'it'\\''s'"

: >"$STUB_LOG"
if "$HERE/adb.sh" type "مرحبا" 2>"$T/err"; then fail "non-ASCII type succeeded"; fi
grep -q 'non-ASCII' "$T/err" || fail "non-ASCII message"
if grep -q 'input text' "$STUB_LOG"; then fail "sent non-ASCII text"; fi
ok "non-ASCII type exits 1 without sending"

"$HERE/adb.sh" key back >/dev/null
eq "key back" "$(lastcall)" "shell input keyevent 4"
"$HERE/adb.sh" swipe up >/dev/null
eq "swipe up" "$(lastcall)" "shell input swipe 540 1800 540 600 300"

path=$("$HERE/adb.sh" shot home)
eq "shot prints path" "$path" "$T/shots/home.png"
eq "shot writes bytes" "$(wc -c <"$path")" "8"
if STUB_EMPTY_SHOT=1 "$HERE/adb.sh" shot empty 2>/dev/null; then fail "empty shot succeeded"; fi
[ ! -e "$T/shots/empty.png" ] || fail "empty shot left a file"
ok "empty shot fails"

out=$("$HERE/adb.sh" set dark on)
eq "set dark prints was" "$out" "was: no"
eq "set dark sends command" "$(lastcall)" "shell cmd uimode night yes"
eq "set font prints was" "$("$HERE/adb.sh" set font 1.3)" "was: 1.0"
eq "set font sends command" "$(lastcall)" "shell settings put system font_scale 1.3"
eq "set locale prints was" "$("$HERE/adb.sh" set locale com.x fr)" "was: en-US"
eq "set locale sends command" "$(lastcall)" "shell cmd locale set-app-locales 'com.x' --locales 'fr'"
"$HERE/adb.sh" set locale com.x >/dev/null
eq "set locale resets with empty tag" "$(lastcall)" "shell cmd locale set-app-locales 'com.x' --locales ''"

eq "logmark" "$("$HERE/adb.sh" logmark)" "11-20 10:00:00.000"
eq "lognew empty" "$("$HERE/adb.sh" lognew '11-20 10:00:00.000')" "NO NEW ERRORS"
cat >"$STUB_LOGCAT" <<'L'
11-20 10:00:01.000  1234  1234 E foo: from the app
11-20 10:00:02.000  9999  9999 E Other: noise
11-20 10:00:03.000  9999  9999 E AndroidRuntime: FATAL EXCEPTION: main
L
out=$("$HERE/adb.sh" lognew '11-20 10:00:00.000')
case "$out" in *"FATAL EXCEPTION"*) ok "lognew keeps FATAL EXCEPTION" ;; *) fail "lognew lost FATAL EXCEPTION: $out" ;; esac
out=$("$HERE/adb.sh" lognew '11-20 10:00:00.000' com.x)
case "$out" in *"FATAL EXCEPTION"*) ok "lognew with package keeps FATAL EXCEPTION" ;; *) fail "package filter lost FATAL EXCEPTION: $out" ;; esac
case "$out" in *"from the app"*) ok "lognew keeps package pid line" ;; *) fail "package filter lost pid line: $out" ;; esac
case "$out" in *noise*) fail "package filter kept noise: $out" ;; *) ok "lognew drops other pids" ;; esac
rm -f "$STUB_LOGCAT"

printf 'launch com.x\ntap Sign in\n\nexpect Menu\nexpect Nope\ntap Missing\ntap Menu\n' >"$T/flow1"
rc=0
"$HERE/adb.sh" run "$T/flow1" >"$T/out1" 2>/dev/null || rc=$?
eq "run exits 1" "$rc" "1"
eq "run prints one line per executed step" "$(wc -l <"$T/out1")" "5"
parsed=$(python3 -c '
import json, sys
rows = [json.loads(l) for l in open(sys.argv[1])]
print(",".join(str(r["n"]) + ":" + str(r["ok"]).lower() for r in rows))
print(rows[1]["step"])
' "$T/out1")
eq "run continues after failed expect and stops after failed tap" "$(printf '%s\n' "$parsed" | sed -n 1p)" "1:true,2:true,3:true,4:false,5:false"
eq "run keeps spaces in step" "$(printf '%s\n' "$parsed" | sed -n 2p)" "tap Sign in"

printf 'absent Nope\nabsent Menu\nsleep 0\n' >"$T/flow2"
rc=0
"$HERE/adb.sh" run "$T/flow2" >"$T/out2" 2>/dev/null || rc=$?
eq "run absent exits 1" "$rc" "1"
eq "run absent results" "$(python3 -c '
import json, sys
print(",".join(str(json.loads(l)["ok"]).lower() for l in open(sys.argv[1])))
' "$T/out2")" "true,false,true"

printf 'tap a"b\\c\n' >"$T/flow3"
rc=0
"$HERE/adb.sh" run "$T/flow3" >"$T/out3" 2>/dev/null || rc=$?
eq "run escapes json" "$(python3 -c '
import json, sys
print(json.loads(open(sys.argv[1]).readline())["step"])
' "$T/out3")" 'tap a"b\c'

printf 'launch com.x\nsleep 0\n' >"$T/flow4"
"$HERE/adb.sh" run "$T/flow4" >"$T/out4"
eq "run all ok exits 0" "$(wc -l <"$T/out4")" "2"

if "$HERE/adb.sh" wait Nope 1 2>/dev/null; then fail "wait timeout succeeded"; fi
ok "wait times out with exit 1"
eq "wait finds node" "$("$HERE/adb.sh" wait Menu 2)" "found Menu"

if "$HERE/adb.sh" bogus 2>/dev/null; then fail "unknown subcommand accepted"; fi
ok "unknown subcommand fails"
