#/bin/nu

# Usage `nu tests.nu /path/to/shell`
#
# Every test counts as 1 point, total is 30 points.
# Make sure you are satisfied with the result before submitting your work to grading in moodle.
#
# If there are issues with the tests (perhaps some test expects weird whitespace etc.)
# contact Tavo Annus via Teams and I can fix the test.

def contains_all [data: string, vals: list<string>] {
  $vals | all { |v| $data | str contains $v}
}

def test_exit [shell: string] {
  echo 'echo "test123^&*"; exit' | run-external $shell | str contains 'test123^&*'
}

def test_exit_end_of_file [shell: string] {
  echo 'echo " ~    ^&*()())"' | run-external $shell | str contains ' ~    ^&*()())'
}

def test_ls [shell: string] {
  mkdir /tmp/its8020/test_ls
  cd /tmp/its8020/test_ls
  mkdir "a123b $$~^"
  touch "123abc"
  touch " _ "
  let resp = echo 'ls' | run-external $shell
  contains_all $resp ["a123b $$~^", "123abc", " _ "]
}

def test_ls_dir [shell: string] {
  mkdir /tmp/its8020/test_ls_dir
  cd /tmp/its8020/test_ls_dir
  mkdir "a"
  touch " "
  touch "c"
  cd /tmp/its8020/
  let resp = echo 'ls test_ls_dir' | run-external $shell
  contains_all $resp ["a", " ", "c"]
}

def test_ls_missing_dir [shell: string] {
  mkdir /tmp/its8020/test_ls_missing_dir
  cd /tmp/its8020/test_ls_missing_dir
  mkdir " a"
  touch " a/b"
  let resp = echo 'ls a' | run-external $shell | complete
  ($resp.stdout | str trim) == '' and $resp.exit_code != 0
}

def test_cd [shell: string] {
  mkdir /tmp/its8020/test_cd
  cd /tmp/its8020/test_cd
  mkdir "cd"
  touch "cd"
  'secret 123' | save "cd/inner.txt"
  let resp = echo 'cd cd && cat inner.txt' | run-external $shell
  $resp | str contains "secret 123"
}

def test_cd_to_file [shell: string] {
  mkdir /tmp/its8020/test_cd_to_file
  cd /tmp/its8020/test_cd_to_file
  touch "file"
  let resp = echo 'cd file; echo "alive"; cd file' | run-external $shell | complete
  $resp.exit_code != 0 and ($resp.stdout | str trim) == 'alive'
}

def test_expand_home [shell: string] {
  let resp = echo 'echo ~' | run-external $shell | str trim
  $resp == $env.HOME
}

def test_expand_dot [shell: string] {
  mkdir /tmp/its8020/test_expand_dot
  cd /tmp/its8020/test_expand_dot
  echo 'touch ./file' | run-external $shell
  let len = ls | where name == 'file' | length
  $len == 1 and (ls | length) == 1
}

def test_expand_wildcard [shell: string] {
  mkdir /tmp/its8020/test_expand_wildcard
  cd /tmp/its8020/test_expand_wildcard
  echo 'touch foo.md' | run-external $shell
  touch 'fox'
  touch 'foo.txt'
  let resp1 = echo 'echo fo*' | run-external $shell
  let resp2 = echo 'echo foo.*' | run-external $shell
  let success1 = contains_all $resp1 ['foo.md', 'fox', 'foo.txt']
  let success2 = (contains_all $resp2 ['foo.md', 'foo.txt']) and ($resp2 | str contains 'fox' | not $in)
  $success1 and $success2
}

def test_pipe_stdout [shell: string] {
  mkdir /tmp/its8020/test_pipe_stdout
  cd /tmp/its8020/test_pipe_stdout
  echo 'echo "pass" > out' | run-external $shell
  (cat out) == "pass"
}

def test_pipe_stderr [shell: string] {
  mkdir /tmp/its8020/test_pipe_stdout
  cd /tmp/its8020/test_pipe_stdout
  echo 'bash -c "echo err_pass >&2" 2> err' | run-external $shell
  (cat err) == "err_pass"
}

def test_pipe_external_external [shell: string] {
  let resp = echo 'echo abc123 | cat' | run-external $shell | str trim
  $resp == 'abc123'
}

def test_pipe_long_chain [shell: string] {
  mkdir /tmp/its8020/test_pipe_long_chain
  cd /tmp/its8020/test_pipe_long_chain
  touch abc
  let resp = echo 'ls | cat | cat | cat | cat | cat | cat | cat | cat | cat | cat | cat | cat | cat | cat | cat | cat | cat | cat | cat | cat | cat' | run-external $shell | str trim
  $resp == 'abc'
}

def test_pipe_big_data [shell: string] {
  let resp = echo 'head -c 100000 /dev/zero | wc -c' | run-external $shell | str trim
  $resp == '100000'
}


def test_chain_commands [shell: string] {
  let resp = echo 'printf "foo\nbar\nbaz" | head -n 2 | tail -n 1 | cat' | run-external $shell | str trim
  $resp == 'bar'
}

def test_pwd [shell: string] {
  mkdir /tmp/its8020/test_pwd
  cd /tmp/its8020/test_pwd
  let resp1 = echo 'pwd' | run-external $shell | str trim
  let resp2 = echo 'cd /tmp; pwd' | run-external $shell | str trim
  $resp1 == (pwd) and $resp2 == "/tmp"
}

def test_alias [shell: string] {
  let resp = echo r#'
    alias a=echo
    alias b=a
    alias c="b foo"
    c
  '# | run-external $shell | str trim
  $resp == "foo"
}

def test_alias_print [shell: string] {
  let resp1 = echo 'alias a="xyz123"; alias' | run-external $shell | str trim 
  let resp2 = echo 'alias a="xyz123"; alias a' | run-external $shell | str trim
  let success1 = contains_all $resp1 ["a", "=", "xyz123"]
  let success2 = contains_all $resp2 ["a", "=", "xyz123"]
  $success1 and $success2
}

def test_variables_simple [shell: string] {
  let resp = echo 'FOO=123; BAR=abc; echo "$BAR $FOO"' | run-external $shell | str trim
  $resp == 'abc 123'
}

def test_variables_complex [shell: string] {
  let resp = echo r#'
    FOO=123
    BAR=abc
    FOO='$BAR'

    echo "bar: $BAR, foo: $FOO"
  '# | run-external $shell | str trim
  $resp == 'bar: abc, foo: $BAR'
}

def test_variables_unset_vanishes [shell: string] {
  let resp = echo 'FOO=123; echo "a $BAR $FOO"' | run-external $shell | str trim
  $resp == 'a  123'
}


def test_complex_syntax [shell: string] {
  let resp = echo r#'
    alias a=echo
    FOO="                                                  |"
    alias b=exit
    RES="$FOO"
    printf "a\nb\nc\nd\ne" | head -n 4 | tail -n 3; true && false; echo "a" && echo '$RES' && echo "$RES" 
    '# | run-external $shell | str trim
  $resp == 'b
c
d
a
$RES
                                                  |'
}

def test_background_process_does_not_block [shell: string] {
  let resp = echo r#'
    bash -c "sleep 5; echo here" &
    sleep 1
    echo -n "there"
    sleep 1
    echo -n " "
    sleep 4
    exit
  '# | run-external $shell | str trim
  $resp == 'there here'
}

def test_background_process_fg_makes_it_block [shell: string] {
  let resp = echo r#'
    bash -c "sleep 5; echo -n here" &
    sleep 1
    wait
    echo -n " "
    echo -n "there"
  '# | run-external $shell | str trim
  $resp == 'here there'
}

def test_background_process_stdin_detatched [shell: string] {
  let resp = echo r#'
    cat > /dev/null & 
    echo -n "foo"
    cat > /dev/null & 
    echo -n " bar"
    cat > /dev/null & 
    echo -n " baz"
  '# | run-external $shell | str trim
  $resp == 'foo bar baz'
}

def test_can_run_itself [shell: string] {
  let resp = echo $'
    echo "echo inner" | ($shell)
  ' | run-external $shell | str trim
  $resp == 'inner'
}

def test_chain_and [shell: string] {
  let resp1 = echo 'true && echo here' | run-external $shell | str trim
  let resp2 = echo 'true && false && echo here; true exit' | run-external $shell | str trim
  $resp1 == 'here' and $resp2 == ''
}

def test_chain_or [shell: string] {
  let resp1 = echo 'false || echo here' | run-external $shell | str trim
  let resp2 = echo 'false || true || echo here' | run-external $shell | str trim
  $resp1 == 'here' and $resp2 == ''
}

def test_last_status_variable [shell: string] {
  let resp = echo 'false; echo $?; false' | run-external $shell | complete
  ($resp.stdout | str trim) == '1' and $resp.exit_code == 1
}



def main [shell: string] {
  rm -rf /tmp/its8020/
  let results = [ 
    { test_exit $shell },
    { test_exit_end_of_file $shell },
    { test_ls $shell },
    { test_ls_dir $shell },
    { test_ls_missing_dir $shell },
    { test_cd $shell },
    { test_cd_to_file $shell },
    { test_expand_home $shell },
    { test_expand_dot $shell },
    { test_expand_wildcard $shell },
    { test_pipe_stdout $shell },
    { test_pipe_stderr $shell },
    { test_pipe_external_external $shell },
    { test_pipe_long_chain $shell },
    { test_pipe_big_data $shell },
    { test_chain_commands $shell },
    { test_pwd $shell },
    { test_alias $shell },
    { test_alias_print $shell},
    { test_variables_simple $shell},
    { test_variables_complex $shell},
    { test_variables_unset_vanishes $shell},
    { test_complex_syntax $shell},
    { test_background_process_does_not_block $shell},
    { test_background_process_fg_makes_it_block $shell},
    { test_background_process_stdin_detatched $shell},
    { test_can_run_itself $shell},
    { test_chain_and $shell },
    { test_chain_or $shell },
    { test_last_status_variable $shell },
  ] | each { |test|
    let name = view source $test | split row ' ' | get 1
    print -n $name
    let result = do $test
    if $result { print $' (ansi green)PASS(ansi reset)' } else { print $' (ansi red)FAIL(ansi reset)' }
    { name: $name, result: $result }
  }

  print $results

  let passed = $results | where result == true | length
  let total_count = $results | length

  print $'($passed)/($total_count) tests passed'
}
