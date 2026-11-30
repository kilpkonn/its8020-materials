#import "lib.typ": *

#show: project.with()

#slide[
  #set page(header: none, footer: none, margin: 3em)

 
  #text(size: 1.3em)[
    *Foreign function interface*
  ]

  ITS8020

  #metropolis.divider
  
  #set text(size: .8em, weight: "light")
  Tavo Annus

  Nov 17, 2026
]

#slide[
  See: https://slightknack.github.io/rust-abi-wiki/intro/intro.html
]

#slide[
  = What is ABI
  ABIs describe two main facilities:

  - How data is laid out in memory
  - How functions are called.

  #note[
    The C ABI is "the oldest" ABI, dating back to C.
    The C ABI can be used from Rust through the use of `extern "C"`.
  ]
]

#slide[
  = What is ABI

  Comparing to other fields of engineering:
  - Code is same as drawings/models - API for interfaces
  - Binary is same as built item - ABI for interfaces
]

#slide[
  = What does it mean for an ABI to be stable?

  A stable ABI means that a compiler will consistently produce the same ABI for an executable across versions.

  #note[
    Rust has no stable ABI nor is it planning to add one.
  ]
]

#slide[
  = Why is a stable ABI a good thing?

  Stable ABI enables dynamic linking, incremental compilation over different compiler versions, hot reloading and more...
  
]

#slide[
  = Why is a stable ABI a bad thing?

  It doesn't let you change it therefore you cannot improve it.

  See #link("https://web.archive.org/web/20251228090001/outerproduct.net/boring/2021-05-07_abi-wrong.html")[Your ABI is Probably Wrong]
]

#slide[
  = How to use stable ABI in Rust
  You reuse C ABI.
]

#slide[
  = Data types
  ```rs
  #[repr(C)]
  struct Foo {
    a: bool,
    b: u64,
  }
  ```
  #note[
    `repr(packed)` and `repr(align(n))` are modifiers on `repr(C)`.
  ]
]

#slide[
  = Data types
  ```rs
  #[repr(C)]
  enum Foo {
    A, B, C
  }
  ```
  #note[
    `repr(C)` is same as `repr(u*)` for fieldless enums.
  ]
  See https://doc.rust-lang.org/nomicon/other-reprs.html
]

#slide[
  = Functions
  ```rs
  // Explicitly "C"
  extern "C" fn foo(arg: bool) -> u32 { todo!() }
  // Implicitly "C"
  extern fn bar(arg: bool) -> u32 { todo!() }
  ```

  _Can we call them from C?_
]

#slide[
  = Functions

  ```rs
  // Turn off name mangling
  #[unsafe(no_mangle)]
  extern foo(arg: bool) -> u32 { todo!() }
  ```
]

#slide[
  = Linking against C
  ```rs
  extern "C" {
    // Use same name as Rust
    fn foo(arg: bool) -> u32;
    
    // Explicitly specify name
    #[link(name = "bar_in_c")]
    fn bar() -> f32;
  }
  ```
]

#slide[
  = Specifying files to link against
  ```rs
  // build.rs
  fn main() {
    // Tell which lib to link
    println!("cargo:rustc-link-lib=libmysharedlib");
    // Tell where to search
    println!("cargo:rustc-link-search=/opt/lib/abc");
  }
  ```
]

#slide[
  = Useful tools
  - #link("https://github.com/rust-lang/rust-bindgen")[`rust-bindgen`]
  - #link("https://github.com/mozilla/cbindgen")[`cbindgen`]
  - #link("https://github.com/rust-lang/cc-rs")[`cc-rs`]
  - #link("https://github.com/PyO3/pyo3")[`PyO3`]
  - #link("https://github.com/mlua-rs/mlua")[`mlua`]
]

#new-section[`unsafe`]

#slide[
  = `unsafe` superpowers

  1. Dereference a raw pointer
  2. Call an unsafe function or method
  3. Access or modify a mutable static variable
  4. Implement an unsafe trait
  5. Access fields of unions


  See https://doc.rust-lang.org/book/ch20-01-unsafe-rust.html
]

#slide[
  ```rs
  extern "C" {
    fn puts(s: *const i8);
  }

  fn main() {
    let msg = b"Hello from Rust!\0".as_ptr() as *const i8;
    unsafe {
        puts(msg);
    }
  }
  ```
]

#slide[
  Best practice is to wrap all C function calls in safe Rust functions to guarantee safety

  #note[
    Note that the function has to be safe to call from anywhere, not just from your current implementation.
    This includes multi-threaded code!
  ]
]

#slide[
  = Miri

  Useful tool for checking for UB.

  Not static, checks are dynamic and need program execution

  Not exhaustive, i.e. does not give guarantee (like address sanitizers)

  https://github.com/rust-lang/miri
]

#slide[
  = `libc`
  Most of Rust is built "on top" of `libc` as that is stable "wrapper of syscalls".

  Rust has official library #link("https://github.com/rust-lang/libc")[`libc`] to interact with it.

  #note[
    It is called `libc` for historical reasons, it doesn't mean it has to be implemented in `C`.
    For example, there is also #link("https://gitlab.redox-os.org/redox-os/relibc")[relibc]
  ]
]

#slide[
  = Rust `std`, `core` and `alloc`
  In rust standard library `std` is composed of
  1. `core` - language "core" functionalities
  2. `alloc` - functionalities that require heap allocation
  3. Functionalities built on "syscalls"/OS

  #note[
    First two (`core` and `alloc`) can be used in `#[no_std]` environments e.g. on bare metal.
  ]
]