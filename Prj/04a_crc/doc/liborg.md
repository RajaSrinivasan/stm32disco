# Library Organization

```
This chapter is based on the projects:

- 04a_crc
- 00_toolkit
```
## Projectlet Goals

Goals of this projectlet are:

- Replicate the **crc** project
- Evolve an architecture of a toolkit that can be the platform for all other projects. In fact this layer should be able to serve as the starting point for a fullblown application with a few cooperating applications.
- Expectation is for the addition of standard features such as application health annunciation through an LED, a log, a terminal like command line interface to be included transparently in the application without major efforts - excepting hardware dependencies.

## Organization of the codebase

We take a breather now to revise our code organization for enabling quick composition of new projects. In particular an approach to a library of modules to support common functions began to evolve in the previous projects. Based on our experiments, in this projectlet, the design of a **toolkit** is attempted. In particular an application oriented library layer **toolkit** is introduced to shield applications somewhat from having to reengineer many standard support functions.

In particular the earlier project **crc** layered on top of such a toolkit simply includes the library in its project file and application itself is very simple problem oriented code. The toolkit is included as:

{{< include ../.codemd/inctoolkit.md >}}

As an aside, the above fragment illustrates, an abstract project file **common.gpr** is designed for inclusion into other projects - in order to standardize compiler switches and the like:

{{< include ../.codemd/comswitch.md >}}

## Simplified application

The toolkit does not have a great impact on the application code as shown:

{{< include ../.codemd/toolkituse.md >}}

The logs should now be a bit more fanciful, with automatic timestamps, logging level support and a way to identify the ***source*** of a log line. The entire log channel now can support multiple generator.

The library is incorporated in the application as:

{{< include ../.codemd/toolkitwith.md >}}

All of this has a very familiar feel though the target environment is an embedded bare metal platform. It will be a challenge to use an entirely different board without changing the application code - which will be addressed in the next book in this series.

### Example run

When this application is run, several features are illustrated - an LED blinks, the logs are richer, the log level (I for informational and W for warning) as described in **toolkit.logs** and source (Crc) are clearly identified:

```
17:50:16 -W- [Crc...] : CRC(The quick brown fox jumps over the lazy dog) is: 1ce6cfb1
17:50:18 -I- [Crc...] : The is: 0cbeb623
17:50:20 -I- [Crc...] : quick is: 35243e17
17:50:22 -I- [Crc...] : brown is: 5b50750a
17:50:24 -I- [Crc...] : fox is: f3342c74
17:50:26 -I- [Crc...] : jumps is: 3eb7d624
17:50:28 -I- [Crc...] : over is: fcfca4eb
17:50:30 -I- [Crc...] : the is: 949d00c3
17:50:33 -I- [Crc...] : lazy is: 59f8a6e2
17:50:35 -I- [Crc...] : dog is: a4c70a72
17:50:35 -W- [Crc...] : CRC(The quick brown fox jumps over the lazy dog) is: 1ce6cfb1
17:50:37 -I- [Crc...] : The is: 0cbeb623
17:50:39 -I- [Crc...] : quick is: 35243e17
17:50:41 -I- [Crc...] : brown is: 5b50750a
17:50:43 -I- [Crc...] : fox is: f3342c74
17:50:45 -I- [Crc...] : jumps is: 3eb7d624
```

In addition, with very little additional actions, a **terminal** is automatically created and is operational. A session that exercises the CRC from the terminal:

```
led      - [blue|green|red|orange|ext] toggles the led
crc      - hex string or quoted string to compute and display CRC
cli> crc aabbccdd
19354eb8
eb863705 "AdaCore"

CRC of c 
       [ 305419896,  3735928559] is: d92b271b
Calculated as a block is: d92b271b
CRC of 
       [ 1,  2,  3,  4] is: 955ae3fd
Calculated as a block is: 955ae3fd
CRC of  1 bytes is: c3c5c0cc
CRC of  2 bytes is: 63375ec3
CRC of  3 bytes is: 615eab4a
CRC of  4 bytes is: 1dabe74f
CRC of  5 bytes is: ba237be3
CRC of  6 bytes is: 5ff5c445
CRC of  7 bytes is: 5afe83d0
CRC of  8 bytes is: a3141bda
cli> 
```
Of course, the commands are implemented as part of the toolkit but in later projects a more application oriented command line support will be illustred.

## Architecture of the library

A library for the embedded environment is quite similar to one for general purpose environments. In this effort, the library consists of several functions imported from the ADL such as **serial_io** and its supporting functions such as **message_buffer**s. These are included in the ADL as examples and not as part of the library itself.

The **toolkit** from the earlier work contributes a package such as **hex** but customized for the embedded platform.

Beyond that all the disparate **support** packages from earlier projects are replicated here under the package **toolkit** in the process making them adaptible to applications easily. All the support that may be hardware related are all collected under a package tree. To summarize the library features the following package tree:


| Package | Function |
|---------|:--------:|
|toolkit | toplevel |
|toolkit.button | Pushbuttons |
|toolkit.cli | command language |
|toolkit.cli.cmd | commands supported |
|toolkit.crc | CRC |
|toolkit.led | LEDs |
|toolkit.led.health | App health |
|toolkit.logs | Text logs |
|toolkit.rng | Random numbers |
|toolkit.rtclsi | Realtime clock |
|toolkit.services | a way to initiate services |

The application crc is an example of applying this as is the **button** projectlet to follow.

The library project is specified similar to the ones for general purpose platforms:

{{< include ../.codemd/libgpr.md >}}

Things to note in this project file are:

- The inclusion of the ADL which is done in this one location and does not have to be repeated in each project.
- By default a static library is created
- The library name is specified as **Toolkit** resulting in libToolkit.a
- A method to have common switches is used - if needed

Most devices (medical or otherwise) will feature multiple low level application modules, of the same architecture and will benefit from this approach of separating the library. The conventional notion of **hardware abstraction layer** HAL is extremely helpful in isolating low level details but the toolkit layer goes further.

### Example: Log service

In particular standard constructs such as **tasks**, **protected objects** can be implemented in this layer to help designers to focus on the application. The logging support provided by the toolkit **toolkit.logs** is a pattern that will be replicated many times. From the application's standpoint, a protected object is the destination and source as needed:

{{< include ../.codemd/logintf.md >}}

In the above, the application uses the **Put_Line** to request a log line but this request is processed only when exclusive access can be granted to the requestor. Only the actual log text generator needs to retrieve these requests using the **Get** interface. 

The log text generator itself is a task:

{{< include ../.codemd/logtask.md >}}

This task has exclusive control of the hardware and leverages the **non blocking** interfaces to the **serial_io** ports. The specifics of the GPIO pins, serial discipline (e.g. 8 bits, 1 stop bit, 115200 baud) are all hidden from the application. In fact the actual text that is generated contains the applications text but additional information such as timestamps are added transparently.

A particular enhancement that will be useful but not implemented is the addition of a CRC to the message. For a log text, it **may** be considered an overhead but in later projectlets, when we apply this pattern to binary data - including sensor feedback and setpoints, such data protection will be mandatory.
