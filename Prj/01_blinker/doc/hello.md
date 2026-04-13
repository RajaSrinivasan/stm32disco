
# Introduction

The equivalent of the famous "Hello World" program in the embedded world is the "blinker" - essentially a demonstration of how to manipulate the GPIO pins - specifically to blink an LED. Leaving the hardware details aside, the software simply needs to set the output of the GPIO pin to High and Low to turn the LED on and off. Blinking then is achieved by adding a delay between the High and Low states.

In this project, we apply the Ada Driver Library [adl](https://github.com/AdaCore/Ada_Drivers_Library/blob/master/README.md) to this problem. The library itself supports many microcontroller families and boards, and we focus in this project on the **STM32F4 Discovery** board. The git repository is setup as a submodule of this [repository](https://gitlab.com/ada23/embedded/stm32f4disco/projects.git) for easy access.

Three variations on this theme are provided for illustration:

- **blinker** - the basic blinker application dealing with the LEDs on the board itself.
- **blinker_ext** - essentiall the same as above except the LED itself is external to the board
- **blinker_morse** - adds a different blinking pattern to the mix - in this case a *Morse code* pattern. Such an application is used in the real world to signal different challenges faced by the application.

## Code walkthrough
### Basic Blinker
### External LED Blinker
### Morse Code Blinker

## Project Setup

Standard environment created by **alire** is modified a little for this project. The pattern is used in all the projects in this group.

{{< include ../.codemd/projsetup.md >}}

### Building the project
### Flashing the binrary to the board


