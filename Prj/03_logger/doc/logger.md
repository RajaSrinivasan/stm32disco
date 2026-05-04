# Logging time

```
This chapter is based on the projectlet 
03_logger
```

## Goals of the project

As the design of an embedded application evolves and we begin to tackle diagnostic needs with tools such as a cli as the first step. The next most critical need is annunciating states and measurements. Proper diagnostics will need a timestamp, events and data in a predictable order from any of the applications implemented in the system. Enumerating the requirements then:

- A clock function is needed that maintains a **real time** clock ie matching the external clock time. The controllers provide **tick**s which is an indication of the progression but is of questionable value in system diagnostics.

- A logging channel that is used by the application. Different functions within the application may be operating independently eg as threads (**task**s in **Ada** terminology). Thus the logging facility must be inherently ***thread safe***.

- The functions implemented in earlier projects - the blinker and the cli were not **multithreaded** and thus only those functions could operate at any time. The terminal (in the cli project) has to wait for user input but cannot hold up a motor control thread (**task**) for instance. Similarly blinking an LED should not hold up other application functions.

In this project, some of the above requirements are addressed - on an experimental basis while the main logging function itself does not benefit from the parallelizing effort. The logging function is simplistic in this project - just logging the clock periodically in its main thread/task.

## Real time Clock

The STM32F4 discovery board incorporates an **RTC** (real time clock) that maintains a **calendar**. This is not extremely accurate and most real applications will probably utilizing a higher accuracy chip and connect an accurate high frequency clock signal in order to maintain the clock. However the onboard RTC (using LSI clocking) will be sufficient for experimentation.

### Initialization

In embedded applications that rely on a clock, it is essential to design in a nonvolatile storage of the clock ie across a power cycle, the clock shall be maintained instead of having to be reinitialized. However in the STM32F4 discovery board, the clock needs initialization with a date, time and day of the week. Once initialized the clock is maintained and can be queried as needed.

{{< include ../.codemd/rtcintf.md >}}

with that the clock is initialized:

{{< include ../.codemd/rtcinit.md >}}

### Adjustment of the clock

It is to be noted that the rtc's accuracy spec will lead to a **drift** in the clock over a period of time. If a **system** has multiple clocks, each drifting at a different rate then a system mechanism will have to be implemented to ensure period synchronization. In this project we provide a cli command to set the date and time which will suffice for experimentation.

By necessity, the initialization above uses a hardcoded date and time and in experimentation, one of the first user actions will be to use the cli to set the clock.

### Consuming the clock

With the above initializations, the clock can be polled periodically and **logged**.

{{< include ../.codemd/loggingmain.md >}}

## Annunciation with the LED

In the previous projects, the LED blinking would end up blocking the entire controller. In this project, each LED is operated by an independent **task** with its own parameters. In a simplistic implementation, only the period of **On** and **Off** are used for illustration. The key learning point of this exercise is to make the operation independent - a **task** and provide a mechanism - messaging - to communicate with the task. 

{{< include ../.codemd/ledtask.md >}}

The above segment parameterizes the led tasks referred to by their **id**s. Each line targets a specific LED and the appropriate task can retrieve the appropriate parameter in its operation.

In conventional platforms, the above **message**ing will be achieved by a combination of **entry**, **accept** and other such features. In the **runtime** that is used in these projects namely **embedded-stm32f4**, they are not supported and an alternative is needed. We use a **protected** intermediary object for this purpose. 

The project file provides the following specifications :

{{< include ../.codemd/tgtenv.md >}}

## Logs transmission

For transmission of the logs, we can utilize one of the **USART** or **UART** peripherals with the **GPIO** pins. Beyond the low level interface, the synchronous discipline adopted for the earlier project **cli** is no longer suitable. The need is to be non blocking so multiple operations can be in progress simultariously. At this level, the logging operation and cli operation are independent consumers of the USART/UART peripherals.

Agail the adl provides examples of such non blocking serial io operations which is replicated in this project, affording us the option to adopt as necessary.

### Non-blocking IO with Serial Ports

From a user's perspective, a channel is defined as a combination of USART and the pins for TX and RX operation. The alternative to polling for operation completion is to connect to an appropriate interrupt - thus enabling other operatings to continue. The specifications for such an interface are:

{{< include ../.codemd/nbserialio.md >}}

Though the specificiation details above are public, behind the scenes, the access to the port has to be exclusive implemented using the **protected** construct:

{{< include ../.codemd/exclusive.md >}}

### Orchestration of IO with interrupts

Since blocking on the IO operations is not desired, **interrupt**s are leveraged to achieve a non blocking transmission. The application connects to the appropriate Interrupt and the processor delivers the interrupt to the specified **interrupt service routine** (ISR).

{{< include ../.codemd/nbisr.md >}}

Once setup transmission of a message proceeds:


{{< include ../.codemd/nbsend.md >}}

In the above, setting up ***Next_Out*** initiates the transmissions - one character at a time starting with the first. Every ***Transmission_Complete*** interrupt should initiate the transmission of the next character and so on:

{{< include ../.codemd/nbxmit.md >}}

The operations continue and when all the required octet's are transmitted, the application is informed by means of the ***Message*** object.

Message transmission proceeds in a similar fashion. In this application, a line terminator is designated and when the terminator is received, the message reception is considered complete. In this application, the logger channel does not handle inputs though an **RX** pin is designated. In the case of the **cli** which leverages the same features will utilize both - transmission and reception by means of the non blocking discipline.

The pattern above is pretty common at the low level of most embedded applications.

## Command Language Interface

With the non blocking serial IO capabilities implemented, the main loop of the **cli** project is easily converted into a **task** functioning in parallel with the application - which is simple logging in this application :

{{< include ../.codemd/clitask.md >}}

### Design constraints

The design implemented and outlined above has imposed certain constraints such as a line terminator for receptions and handling of overflow conditions when the line terminator is not received. Later projects will illustrate how to handle arbitrary length messages with no line terminator designated.

Integrity requirements may also lead to adding a **CRC** based error checking to account for the inevitable glitches.

## Support library

As we are expanding the footprint of the applications, we can see a library evolving. A family of packages under the moniker **support** is part of this project:

```
support.ads
support-cli.ads
support-led.ads
support-logs.ads
support-rng.ads
support-rtclsi.ads
support-services.ads
```

A later project will utilize these directly - illustrating a technique for reuse.

## Development Insights

Software development for microcontrollers at the low level is all about interfacing with memory mapped features through interface registers. In most environments, a **Hardware Abstraction Layer** protects engineers from having to dig down too deep into the complications of register manipulation. Thus far the previous projectlets we were shielded by the ADL.

In this projectlet, we utilize the **realtime clock** and build our own HAL. In this effort, the necessary definitions such as register components, bit fields, addresses etc are provided by the ADL in the form of the [SVD](https://open-cmsis-pack.github.io/svd-spec/latest/index.html) translations. Most ARM Cortex architecture microcontrollers provide a complete description in this form.

```
STM32_SVD.RCC
STM32_SVD.PWR
STM32_SVD.RTC
```

The above packages enable the proper initialization and setting the date and time and retrieving them from the registers.
