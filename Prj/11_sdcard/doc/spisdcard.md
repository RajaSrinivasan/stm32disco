# SPI and sdcards

```
This chapter is based on the projectlet :

- 11_sdcard


```

## Projectlet Goals

In the embedded world, we have so far experimented with serial communication with **USART** and **I2C**. Another important communications architecture is [**spi**](https://en.wikipedia.org/wiki/Serial_Peripheral_Interface). The key differentiator for **spi** being dedicated lines for input and output. In addition inherently it supports multiple members of a network - with a dedicated **chip select** line to indicate which particular partner device a microcontroller wants to interface with. The protocol versatility enables higher throughput and is often useful for interfacing with **sdcard**s, other microcontrollers and ***adc***s.

Choosing the **sdcard** to illustrate the power of **spi** draws us into file systems and the peripheral storage volumes. Most of this support is available off the shelf from the **adl** which will be utilized in this projectlet.

### The roadmap 

- An off the shelf [device](https://www.amazon.com/dp/B07X478BPL?ref=ppx_yo2ov_dt_b_fed_asin_title) is chosen for this experiment. With a receptacle for the standard microsd card and the peripheral lines clearly marked, this card is highly suitable for experimentation.

- The **stm32f4** provides 3 **spi** devices of which this projectlet uses **SPI_2**

This leads to the following connection diagram:

![sdiwiring](sdcardwiring.png "STM32F4 wiring for sdcard")

- The diagram above shows the sdcard requiring a 5V VCC connection as opposed to 3.3V in many sensor applications. This implies some special handling if we mix the sdcard with other peripherals depending on spi.

- The software to drive this architecture has the basic **spi** layers, **sdcard** interactions and at the highest layer - the handling of the ***volume*** and a ***filesystem***.
  
- The application **sdcard_log** will be simple just writing a line of output to the sdcard periodically and also logging the data using the serial port logging tool used in this project.

- The application **sdapp** just leverages the projectlet **light** to add the ability to receive a time update message from the host. It also illustrates reading from the sdcard; a simple file containing the application name is read in.

## Interfacing with the SPI

This projectlet chooses **SPI_2** as the peripheral to use and the architecture above is firmed up in the following fragment:

{{< include ../.codemd/spienv.md >}}

Correspondingly the SPI bus initialized thus:

{{< include ../.codemd/spiinit.md >}}

Since the bus can potentially accommodate multiple members, for each transaction a particular ***pair*** needs to be selected using the **chip select** pin. The pin is initialized as shown above. The default state for each device is **deselected** and before interacting with a device it has to be **select**ed. As shown below, the deselected state is a **1** or **high** on the pin.

{{< include ../.codemd/seldesel.md >}}

### sdcard Specific interactions

The protocol for the microsdcards includes several commands:

{{< include ../.codemd/sdcmds.md >}}

Of course each command will be accompanied by distinct payloads:

{{< include ../.codemd/sdsendcmd.md >}}

Such interactions of course presume the completion of an initialization:

{{< include ../.codemd/sdinit.md >}}

Most high level operations require a series of interactions with the sdcard firmware as illustrated in the initialization sequence above.

## Logging to the sdcard

For a file system, the **sdcard** of course is very versatile. It is often used to boot into **embedded linux** or even a desktop system like on **raspberry pi** systems. However **FAT** and its derivatives like FAT32 or NTFS are more broadly used - examples being most camera and video recording devices. The framework we have specifically supports only FAT32 file systems. 

In this projectlet, the usage is very simple - append a line of text periodically to a particular file on the sdcard. This of course requires the following steps:

- Mount the device for access e.g. as "/"
- A file is created
- A line is appended periodically

For simplificity, the file is **open**ed for every line and closed in this example.

{{< include ../.codemd/logsd.md >}}

The middleware supplied by **adl** supports the data transfers:

{{< include ../.codemd/sdappend.md >}}

### Loading the app name from the sdcard

Once the sdcard is mounted as a volume, loading data from a file becomes fairly trivial. Note that the FAT file system is case agnostic in file and directory names as easily confirmed in the example:

{{< include ../.codemd/sdappload.md >}}

### Date and Time

The microcontroller uses the onboard clock which needs to be initialized to the date and time. We inherit the appropriate support
from the the earlier projectlet **light** :

{{< include ../.codemd/borrow.md >}}

This requires a host application to package up the timestamp periodically to send. 

As the following log illustrates, the microcontroller changes its clock upon receiving the timestamp update.


```
00:07:29   -I-   [HEATER]  Sample 88 uptime_ms=435001 SD=OK
00:07:34   -I-   [HEATER]  Sample 89 uptime_ms=440001 SD=OK
16:53:09   -I-   [servic]  Unpacked Message Type : 81 Length 0d
16:53:12   -I-   [HEATER]  Sample 90 uptime_ms=445001 SD=OK
16:53:17   -I-   [HEATER]  Sample 91 uptime_ms=450001 SD=OK
16:53:22   -I-   [HEATER]  Sample 92 uptime_ms=455001 SD=OK
16:53:28   -I-   [HEATER]  Sample 93 uptime_ms=460001 SD=OK
16:53:33   -I-   [HEATER]  Sample 94 uptime_ms=465001 SD=OK
```