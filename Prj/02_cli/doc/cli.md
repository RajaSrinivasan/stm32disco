# Diagnostic Interactions - command language interface

In this project, consideration of debugging of practical real applications is the focus. All embedded applications need a way to communicate statuses, ability to parametrize operations and so on. During development it is critical to make it easy and convenient to add diagnostic features. A command language interface support is developed.

## Essential needs

A **cli** support needs to be somewhat similar to a **shell** in a richer environment like **Linux**. User enters a command and the system responds with an answer. In the embedded world, the hardware support utilized is a pair of **GPIO** pins - one to transmit and another to receive using a simple serial interface protocol.

The **adl** has provided some examples of implementing such a serial interaction. For simplicity we adopt a ***blocking*** protocol for this communication. The choice of using interrupts to avoid blocking will be illustrated in a later project.

## Import of the support

The support for the basic Serial Communication is not in theory part of the **adl** but more of the **examples** component of the adl. Hence we copy the relevant code into a directory called **imports** thus affording us the opportunity to adapt the code to our needs. This pattern is used in other projects as a practise.

## Interaction

Once the basic support for serial communication is available, the classic **REPL** can be implemented:

{{< include ../.codemd/interaction.md >}}

In its essence the system needs a way to send output to the user and another to accept a command. In this implemenation, it is fully simplex - no parallel transmissions - supported using the interface spec :

{{< include ../.codemd/termio.md >}}

The user entered line is analyzed and dispatched to an implementing function as follows:

{{< include ../.codemd/cmdanalysis.md >}}

An example command **random** may be implemented as:

{{< include ../.codemd/cmdrandom.md >}}

As shown above, the actual random number generation utilizes the **hardware** random number generator provided by the STM32 as indicated:

{{< include ../.codemd/funcrandom.md >}}

Slightly more involved might be multiword commands eg. :

{{< include ../.codemd/multiword.md >}}

To summarize, a REPL module can be added to the application and will be extremely useful as a diagnostic tool during development. It is not anticipated that such support will be released to production - except with extreme precautions.

This implementation suffers from the limitation that it is "simplex" in that the primary logic is single threaded and when the system is awaiting user input, no other operations can go on. In later improvements this restriction will be lifted.

## Serial communication using GPIO pins

