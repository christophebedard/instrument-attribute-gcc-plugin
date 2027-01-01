#!/bin/bash
# Copyright (c) 2027 Nimantha Kariyakarawana
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

if [[ $# -ne 2 ]] ; then
  echo 'Usage: run_args_tests.sh GCC PLUGIN'
  exit 1
fi

gcc=$1
plugin=$2
result=0

# Compile an empty file with the given plugin argument
function compile() {
  ${gcc} -fplugin=${plugin} -fplugin-arg-instrument_attribute-$1 -c -x c /dev/null -o /dev/null 2>&1
}
function assert_accepted() {
  local output
  if ! output=$(compile "$1") ; then
    echo -e "\tArgument not accepted: $1\n${output}"
    result=1
  fi
}
function assert_error() {
  local output
  if output=$(compile "$1") || ! grep -q "error: .*$2" <<< "${output}" ; then
    echo -e "\tExpected error '$2' for argument: $1\n${output}"
    result=1
  fi
}

echo "Checking plugin arguments"

assert_accepted "debug"
for list in include-file-list include-function-list include-exact-function-list ; do
  assert_accepted "${list}=a,b"
  # Empty elements
  assert_accepted "${list}="
  assert_accepted "${list}=,"
  assert_accepted "${list}=a,,b"
  # Missing value
  assert_error "${list}" "needs a value"
  # Misspelt argument
  assert_error "${list}s=a" "unknown argument"
done
assert_error "inclde-function-list=a" "unknown argument"
assert_error "debugg" "unknown argument"

if [[ ${result} -ne 0 ]] ; then
  echo 'Plugin argument tests failed!'
  exit 1
fi
echo 'Plugin argument tests passed!'
