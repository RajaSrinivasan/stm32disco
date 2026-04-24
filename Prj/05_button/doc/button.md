# Pushbutton

```
This chapter is based on the projectlet:

- 05_button

```
## Projectlet Goals

Goals of this projectlet are:

- Demonstrate the application of the **toolkit** library
- Support the onboard pushbutton
- Support an external pushbutton - which will require specifying and initializing the hardware
- Reflect the state of the pushbutton (pushed/released) in setting the LED On or Off

## Dual applications

This projectlet delivers the solutions in two different applications **button** for the onboard pushbutton and **button_ext** for an external pushbutton.
The significant difference between the two are the hardware specification and the initialization required. The external application pushbutton is mapped to a particular GPIO pin. In addition the interface is configured to match the design of the pushbutton itself.

{{< include ../.codemd/btnconn.md >}}

As indicated, the clock is enabled explicitly for this interface, and further configuration is required. While the mode **Input** is expected the **pull_up resistor** specification which depends on the pushbutton design and the available onboard digital circuitry is more involved and is outside the scope of this book. 

The application itself is demonstrative:

{{< include ../.codemd/extbtn.md >}}

The button is monitored at 10Hz reflecting the state setting or clearing the red LED. Clearly the LED hardware has not been abstracted out but easily done. In the operation itself however, the application **health** LED is included automatically and the green LED blinks independent of the main loop which monitors the button state.
