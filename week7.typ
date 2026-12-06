#import "lib.typ": *

#show: project.with()

#slide[
  #set page(header: none, footer: none, margin: 3em)

 
  #text(size: 1.3em)[
    *Windowing systems: Xorg and Wayland*
    
    *Design and architecture*
  ]

  ITS8020

  #metropolis.divider
  
  #set text(size: .8em, weight: "light")
  Tavo Annus

  Dec 8, 2026
]

#slide[
  Windowing systems are not only about drawing stuff,
  they also handle inputs/outputs and do lots of other stuff.
]

#new-section[
  Xorg
]

#slide[
  = Xorg
  X.Org is a non-profit corporation chartered to research, develop, support, organize, administrate, standardize, promote, and defend a free and open accelerated graphics stack.

  The most well known project is the X Window System and it's implementation the X.Org Server.
  #note[
    Xorg, X11, X server etc. are often used to refer to same thing.
  ]
]

#slide[
  Good guide for X11: https://www.x.org/wiki/guide/concepts/#index1h2
]

#slide[
  = X Window System
  - Client - Server model
  - Clients tell what to draw, inputs, etc.
  - Server communicates with kernel to draw, or forwards events
  - Most commonly Unix sockets are used for IPC
  - Other options are available as extensions
  #note[
    Client and server can be confusing as server may be on you laptop (drawing graphics) while the client may be "on server" telling what to draw.
  ]
]

#slide[
  #figure(
    image("fig/x-architecture.webp")
  )
]

#new-section[
  Wayland
]

#slide[
  Wayland is a communication protocol that specifies the communication between a display server and its clients, as well as a C library implementation of that protocol.

  #note[
    The C library is only for protocol (messages)
  ]
]

#slide[
  = Wayland
  - Throws away Xserver component - now compositor is the server
  - Rendering is done in the app (render to buffer and tell the compositor to use that)

  See wire format #link("https://wayland.freedesktop.org/docs/html/ch04.html#sect-Protocol-Wire-Format")[here].

  #note[
    DRI2 under X: direct rendering achieves the same rendering for X
  ]
]

#slide[
  #figure(
    image("fig/wayland-architecture.webp")
  )
]

#slide[
  Good guide to wayland https://wayland.freedesktop.org/
]

#slide[
  #figure(
    image("fig/wayland-lies.webp")
  )
]

#slide[
  = Mess with GPU drivers
  Two competing protocols:
  - GBM for Mesa (Intel/AMD)
  - EGL for Nvidia
]

#new-section[Related topics]

#slide[
  = Clipboard
  Wiki: https://en.wikipedia.org/wiki/Clipboard_(computing)

  Wayland protocol: https://wayland.freedesktop.org/docs/html/ch04.html#sect-Protocol-data-sharing

  Some options: https://wiki.archlinux.org/title/Clipboard

  On PRIMARY selection: https://wiki.gnome.org/Initiatives/Wayland/PrimarySelection

  Snooping: https://straysheep.dev/blog/2025/06/04/material-clipboard-flow-clipboard-snooping-x11-and-wayland/
]

#slide[
  = Screenshot
  Protocol: https://wayland.app/protocols/wlr-layer-shell-unstable-v1
]

#new-section[Architecture]

#slide[
  See https://www.tedinski.com/ for good articles on SW design and architecture
]

#slide[
  The best approach we have for doing software development is iterative improvement.

  _But what should we prioritize to fix sooner rather than later?_
]

#slide[
  = System boundaries
  A system boundary is a publicly exposed interface that third-party developers are going to use.

  #note[
    Third-party here does not have to reflect truly external party, but it can be other team / developer.
    The important part is that getting them to change something is HARD.
  ]
]

#slide[
  = System boundaries
  System boundaries are more important than rest of the program as braking changes are more costly there.

  As a rule of thumb, system boundaries take the form of versioned artifact of some kind.

  #note[
      We version it as we know, we will have to change it and likely brake it at some point.
  ]
]

#slide[
  = Are system boundaries found or created?
  Sometimes system boundaries are found when external users start using your program.

  In other cases, they are created, advertised and then users start using it.
]

#slide[
  = Why create system boundary?

  The main reason for creating system boundaries is that it is the ONLY approach to truly re-using code.

  #note[
    Boundaries are not free, as they need maintaining, changes are hard to do and so on...
  ]
]

#slide[
  = Dependencies

  Dependencies of a system are also part of the interface of that system.

  And they are usually hard to change, so most likely part of system boundary.

  #note[
    Not depending on a system means systems are decoupled
  ]
]

#slide[
  = Rules are different at the system boundaries

  _Should you follow DRY at system boundary?_

  _Should the interface be powerful, generic or something in between?_

  _Prefer functions or data?_
]

#slide[
  For every complex problem there is an answer that is clear, simple, and wrong.
]

#slide[
  = Powerful <=> useful

  There is a natural tradeoff between powerful and useful - you cannot make abstraction more powerful without making it less useful.

  #note[
    You can do the opposite tho: make it less powerful without making it more useful.
    That is called poor software design.
  ]
]

#slide[
  = Design duality: Functions vs data interfaces
  - If you only expose functions (and actually some data) you can freely modify the data without braking anything.
  - If you only expose data (and actually some functions) you can freely modify functions without braking anything.

  _Which is most commonly preferred / suggested?_
]

#slide[
  = Documenting functions
  - What inputs?
  - What outputs?
  - Can anything else happen? (panic, modify state)
  - Does something else relate to it?

  #note[
    You should usually prefer types to text.
  ]
]

#slide[
  = Kinds of documentation
  - Reference
  - Example
  - Guide
  #note[
    There are multiple other ways to categorize documentation.
  ]
]

#slide[
  = Notice we haven't touched OOP
  OOP is so popular because it forces us to categorize things:
  It is something we have been taught to do throughout entire life.

  This doesn't mean we are good at it nor does it mean it is necessary to do.

  It just gives low hanging fruits to pick, so we feel progress.
]

#slide[
  = Hot takes on OOP

  How many times have you performed a successful refactor in OOP?
  - Something that wasn't trivial anyway
  - Something that took less time than expected
  - Something that would have taken longer in other language
]

#slide[
  = Everything is a people problem
  When working in a team, every problem (unless solved) is people problem.

  We can spend months arguing about SW architecture and solve the issue by changing people working on it.

  Since we can only know the truth when looking back at things, every technical argument at its core is: "I like this, you like that".
]