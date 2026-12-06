#import "lib.typ": *

#show: project.with()

#slide[
  #set page(header: none, footer: none, margin: 3em)

 
  #text(size: 1.3em)[
    *Testing*
  ]

  ITS8020

  #metropolis.divider
  
  #set text(size: .8em, weight: "light")
  Tavo Annus

  Dec 1, 2026
]

#slide[
   = Why do we write (automated) tests?

   - To find bugs
   - To ensure stability
   - To specify behavior
   - To show usage
]

#slide[
  = Why NOT to write tests?

  - Learn programming / understand system\*
  - Produce code / show progress
  - Create more work
]

#new-section[Example-based vs Property-based / fuzzy]

#slide[
  = Example based

  ```rs
  #[test]
  fn test_reverse() {
    let arr = [1, 2, 3];
    let reversed = [3, 2, 1];
    assert_eq!(reverse(arr), reversed);
  }
  ```
  - Easy to write & debug
  - May serve as example
  - Very limited coverage (especially for unknown bugs)
]

#slide[
  = Property based

  ```rs
  proptest! {
    #[test]
    fn test_double_reverse_idempotent(arr: [i32]) {
      let reversed = reverse(reverse(arr));  
      assert_eq!(reversed, arr);
    }
  }
  ```
  - Hard to write in practice
  - Harder to read
  - Rather high coverage & covers cases you didn't think about
]

#slide[
  = What "properties" to test?
  - Idempotence
  - Panic freedom
  - Invariants
  - Round-trips
  - Different paths, same result
  - Comparison to simpler model
]

#slide[
  = Example-based vs property-based

  - Have some simple example-based tests
  - Prefer property-based tests when meaningfully possible (this is not the place to flex maths skills)
]

#new-section[Where to write tests]

#slide[
  Tests should be concentrated to interfaces that we care about and and that do not change often.

  _So what are these places?_
]

#slide[
  ```rs
  fn step() {
    sense(); // Read and filter sensors
    plan();  // Run SLAM
    act();   // Send commands to actuators
  } 

  
  fn step() {
    sense(); // Read sensors
    plan();  // Filter some sensors & run SLAM
    act();   // Send commands to actuators
  } 
  ```
]

#slide[
  We should only test publicly exposed interfaces that "third-party" developers are going to use.

  #note[Third-party doesn't have to be external, but may be other person / team]
]

#slide[
  = Examples
  Where are these interfaces for:
  - Web backend app?
  - CLI tool?
  - CV library?
  - Linux kernel?
]

#slide[
  = Unit tests

  Sometimes there is a "key" algorithm within bigger system that can be tested separately.

  For example, you may have your own timestamp handling in embedded application and you want to test that in isolation.

  #note[
    In ideal world there would be no such components as they could be extracted to their own libraries
  ]
]

#slide[
  = GNU coreutils

  https://github.com/coreutils/coreutils

  And rust rewrite: https://github.com/uutils/coreutils
  
]

#new-section[More on testing]

#slide[
  = Examples as tests

  Examples can serve as basic example-based tests
  
  Use `cargo test --examples`

  - Verifies examples actually work
  - No need to duplicate same behavior to tests
]

#slide[
  = Documentation tests

  Documentation often contains code examples and they should also be tested

  Use `cargo test --doc`

  See: https://doc.rust-lang.org/rustdoc/write-documentation/documentation-tests.html
]

#slide[
  = Benchmarks

  For performance critical components
  
  Usually run every commit / nightly / weekly

  See: https://github.com/rust-lang/rust-analyzer
]

#slide[
  = Snapshot tests

  Sometimes the requirements are not clear / easy to express.
  For example, how should UI look like?

  Snapshot tests take snapshot of your current state and compare it to previous version.

  Developer has to accept all changes (if any).
]

#new-section[Where it usually goes wrong]

#slide[
  = Asserting too many things

  If part of behavior is unspecified, you should not test it.

  Example:
  - Testing unstable sort algorithm to preserve original order
  - Testing error messages\*

  #note[
    You should test what is stable, e.g. if you consider change in error text to be a braking change then you could/should test it.
  ]
]

#slide[
  = Leaky abstractions

  It is often easier to go inside and assert that some other functions are called on "mocks".
  Very common in OOP languages.

  Usually it means:
  - You either test internals, that shouldn't be tested
  - Your API is more complex than it seems
]

#slide[
  = TDD is mostly for dynamic typing / broken type systems
  
  Main idea is to write tests first to have quick feedback loop that is helpful for all other tasks.

  _How many tests to for `map` function (in Python)?_

  See what #link("https://github.com/python/cpython/blob/main/Lib/test/test_builtin.py#L1404")[Python] does.
]

#slide[
  = TDD is mostly for dynamic typing / broken type systems

  Types limit where we can go wrong, so there is less to test.

  Also we cannot write tests before modelling logic with types.

  _How many tests Rust has?_

  See what #link("https://github.com/rust-lang/rust/blob/main/library/coretests/tests/iter/adapters/map.rs")[Rust] does
]

#slide[
  = LLM to generate tests

  Just to generate tests: pls no!

  But they can be useful heuristic machines to find critical inputs when the input domain is large.
  
  E.g. they are a lot better at finding malicious inputs to your shell than just attempting random strings.
]