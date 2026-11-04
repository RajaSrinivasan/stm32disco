# Digital Communications - I2C

```
This chapter is based on the projectlet:

- 09_i2c

and supported by:

- 98_Utils/09_i2c

```

## Projectlet Goals

Exploration of digital communication discipline using **USART**s exposed a significant weakness - the fact that there is no ***clock*** or ***timing*** as part of the physical layer. This could lead to inconsistencies between the cooperating devices. The invention of protocols such as [**Inter-Integrated Circuit**](https://en.wikipedia.org/wiki/I2C) and other similar derivatives (e.g. I2S, smbus) addressed this challenge amazingly 
well; these protocols have become an essential part of most embedded systems for integrating sensors, actuators and the like.

The architecture has further benefited from the [qwiic](https://www.sparkfun.com/qwiic?srsltid=AU7gw4WpAynZ_pmo4Gog1mE3wqJkyzDN3eQKg7jL_cdkW0LG8H2_hfsq) ecosystem with standardized connectors and the large number of devices. In this projectlet, 2 such devices - a temperature sensor and a digital display are integrated with our microcontroller.

In addition the binary logging discipline developed earlier is applied to transmit the temperature feedback to a (presumably) supervisory level system. Examples of receiving these packages, unpacking using the **nanoprotobuf** library completes the system.

### The roadmap 

At a high level we will build the system to the following architecture.

 ![Sensor Network Architecture](netarch.png)

The temperature sensor will be used to measure the ambient temperature. The temperature converted into centigrade and timestamped will be transmitted over a binary serial interface.

The display is primarily an output device, used as a rotating display of alphanumeric characters or as a minute, second clock.

I2C being an extensible network, additional sensors or other compatible devices can be added with ease.

Further to form a complete system we will add a higher layer system, connecting to the microcontroller using the Serial protocol. 

![Host system based on linux](sysarch.png) 

The serial interface will be used to transmit the temperature readings packed into a **nanoprotobuf** packet. The host will then receive the binary data, unpack and print out the temperature. It is of course feasible to have the host be on the I2C network; most real life devices prefer this approach or an ethernet network to integrate the supervisory systems.

## Sensor Network

The microcontroller serves as the **master** of our I2C sensor network. The controller interacts with each of the **node**s of the network as the application demands. The base protocol dictates the line discipline and the steps of reading and writing. 

{{< include ../.codemd/i2cattach.md >}}

The microcontroller utilizes one of the I2C devices on the board (I2C3) and sets itself up as the master of the network as shown above. The master then determines the data rates 100 Kbps as indicated above. Since the clock is part of the wire, the sensors dont get to choose the speed though not all sensors may be able to support the data rates depending on their function.

Once attached, reading and writing become pretty straightforward given the extensive support provided by the ADL through the packages **stm32.i2c**.

{{< include ../.codemd/i2cread.md >}}

and for writing:

{{< include ../.codemd/i2cwrite.md >}}

Each member usually has its own extensive specifications to be found in the data sheets. 

### Temperature Sensor stts22h

The [stts22h](https://cdn.sparkfun.com/assets/3/0/b/7/6/STTS22h-Datasheet.pdf) temperature sensor, simple though it may seem, has an elaborate datasheet based on which the initializations, configurations are to be achieved before data acquisition. The raw data acquired may require further processing eg in this case conversion to centigrade before applications can utilize those values.

With the toolkit support above, the specific sensor is initialized:

{{< include ../.codemd/tempsetup.md >}}

and the feedback read:

{{< include ../.codemd/tempread.md >}}

The 2 raw bytes provided by the sensor are to be converted into a temperature as the datasheets specify:

{{< include ../.codemd/tempcomp.md >}}

The application then may choose to convert the data into other units such as fahrenheit for logging as shown:

{{< include ../.codemd/tempreadapp.md >}}

This pattern is pretty common in most sensors. In some extreme cases, applications may have to calibrate the sensors and incorporate those into the final calculations.

#### Temperature applications

The primary application **temp** reads the temperature from the device, converts it to fahrenheit, packs it into a nanoprotobuf packet and transmits over a binary serial port. A companion app **capture** runs on a host, receiving the packet, unpacking and printing out the temperature.

{{< include ../.codemd/tempunpack.md >}}

The following log from the utility shows the timestamp and the temperature readings:

```
MType 11 Len 14 3a0c081a1005180120002807301645efa79242ff Checksum : ff >
 0: 7: 22:  Temp 73.33
MType 11 Len 14 3a0c081a100518012000280730174596c39242c3 Checksum : c3 >
 0: 7: 23:  Temp 73.38
MType 11 Len 14 3a0c081a10051801200028073018456c6792423e Checksum : 3e >
 0: 7: 24:  Temp 73.20
MType 11 Len 14 3a0c081a1005180120002807301945b89e9242c2 Checksum : c2 >
 0: 7: 25:  Temp 73.31
MType 11 Len 14 3a0c081a1005180120002807301a454a8c924243 Checksum : 43 >
 0: 7: 26:  Temp 73.27

```

### Alphanumeric Display ht16k33

The alphanumeric display ht16k33 is an intricate device in itself incorporating distinct LEDs for each segment of the ***character*** requiring review of the schematic, data sheets and most importantly [application examples](https://github.com/sparkfun/qwiic_alphanumeric_py). In the prototyping stage, the usual first attempt may well be with the [Arduino](https://www.arduino.cc/) system and often the associated library could serve as a model for our own efforts.

In fact due to the many variations on the display device, the Arduino library was the primary reference source. The driver was migrated to Ada and ADL using a variety of tools **ChatGPT**, **Claude** and manual conversion. 

The interaction with the device follows the usual pattern. Once the network is ***Attach***ed any of the devices on the network can be supported. However the design of the display leads to a layer between the application and the hardware.


{{< include ../.codemd/dispwrite.md >}}

The above segment transmits a set of characters to the device which in turn proceeds by maintaining a temporary buffer translating each character into a pattern:

{{< include ../.codemd/charpatt.md >}}

before it is transmitted to the device. The pattern is directly translated from the Arduino library referenced above.

#### Display Applications

There are 2 different applications in this projectlet:

- watch - every second updates the display with the minute and second 
- disp - displays a rotating display of a long string

## Development Insights

Over the course of developing the projectlets for this book, the ubiquitous AI tools like **ChatGPT** and **Claude** were applied as the search engines for details such as which pins are associated with a certain I2C device and so on. They were extremely helpful but once in a while led me astray. 

In this projectlet, the binary logging support was migrated to **SPARK** and in the process refactored - entirely using the AI tools. The results were rather impressive. The refactoring preserving the user facing specification of the package ***toolkit.messages***, in the process creating a lower level package ***toolkit.packets*** was elegant and paved the way to the development of the supervisory tools.

Migration to **SPARK** (with the help of the AI tools) has rendered the design significantly more robust. In the embedded domain having to deal with interrupts, register access and the like may not always be **SPARK** compatible. The codebase then applies this selectively with some packages being flagges as non SPARK.. 