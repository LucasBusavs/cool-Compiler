#!/bin/bash
# Run from PA5 inside the course container.
set -eo pipefail
export PATH=/var/tmp/cool/bin:$PATH
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -a /workspace/PA2 "$work/"
make -s -C "$work/PA2" lexer >"$work/build" 2>&1 || { tail "$work/build"; exit 1; }
count=0
fail=0
check() {
  local src=$1 expected=$2 input=${3:-} mode pipeline
  local flags=()
  printf '%b' "$input" >"$work/in"
  for mode in default gc stress; do
    case $mode in
      gc) flags=(-g);;
      stress) flags=(-g -t);;
    esac
    for pipeline in reference official integrated; do
      local asm=$work/$pipeline.s
      case $pipeline in
        reference) coolc "${flags[@]}" -o "$asm" "$src";;
        official) ./mycoolc "${flags[@]}" -o "$asm" "$src";;
        integrated)
          "$work/PA2/lexer" "$src" | /workspace/PA3/parser | /workspace/PA4/semant |
            ./cgen "${flags[@]}" -o "$asm" "$src";;
      esac
      # Check symbolic data references even when SPIM never dereferences them.
      echo "$src $mode $pipeline"
      perl -ne 's/#.*//;
        $def{$1}=1 if /^\s*([\w.]+):/;
        $ref{$1}=1 if /\.word\s+([a-zA-Z_][\w.]*)/;
        END {for (keys %ref) {die "undefined $_\n" unless $def{$_}}}' \
           /var/tmp/cool/lib/trap.handler "$asm"
      timeout 15 spim -file "$asm" <"$work/in" >"$work/raw" 2>&1
      grep -q 'Loaded: /var/tmp/cool/lib/trap.handler' "$work/raw"
      if [[ $mode == stress ]]; then grep -q 'Garbage collecting' "$work/raw"; fi
      perl -0777 -pe 's/\A.*?Loaded: [^\n]*\n//s; s/GenGC initialized[^\n]*\n|Garbage collecting \.\.\.\n//g' \
        "$work/raw" >"$work/$pipeline"
      if [[ $pipeline != reference ]]; then
        count=$((count+1))
        if ! diff -u "$work/reference" "$work/$pipeline" ||
           ! grep -Fq -- "$expected" "$work/$pipeline" ||
           grep -Ei 'exception|undefined symbol|syntax error|bad address' "$work/$pipeline"; then
          echo "FAIL $src $mode $pipeline"
          fail=$((fail+1))
        fi
      fi
    done
  done
  echo "checked $src ($count comparisons, $fail failures)"
}
t=/workspace/tests/pa5
check example.cl '0 4 5 4 0 120 4 OO'
check "$t/methods.cl" '11 5 120'
check "$t/order.cl" 1234
check "$t/scope.cl" 110109
check "$t/equal.cl" 10101111
check "$t/io.cl" 'abc=42' 'abc\n41\n'
check "$t/io.cl" 'z=-2' 'z\n-3\n'
check "$t/gc.cl" IO200
check "$t/dispatch.cl" 'Dispatch to void'
check "$t/static.cl" 'Dispatch to void'
check "$t/void.cl" 'Match on void'
check "$t/missing.cl" 'No match in case'
check /var/tmp/cool/examples/hello_world.cl 'Hello, World.'
check /var/tmp/cool/examples/hairyscary.cl 'COOL program successfully executed'
test "$fail" = 0
