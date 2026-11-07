# Supervisors and Setpoints

```
This chapter is based on the projectlet :

- 10_light

and supported by:

- 98_Utils/10_light

```

## Projectlet Goals

As devices become more sophisticated, computational complexity increases - conflicting with performance requirements related to data acquisition and actuators. Translation of the needs of the user - flow rate or temperature for example into low level closed loop control setpoints leads to the need for bi directional communications - which is the focus of this chapter.

Earlier projectlets utilized the **clock** available onboard the microcontroller but had to leverage the **command line** interaction to initialize the date and time of day! In this projectlet, the binary communication channel utilizing an USART is used to send the date and time from the supervisory system. 

In addition, this projectlet illustrates data collection and logging which belong on the supervisory system - thus enabling data analysis.

### The roadmap 

- Packet handling on the supervisory system will be considerably different from the microcontroller where the USART device interactions are in terms of individual characters and potentially interrupts - enabling other application needs to be met. On the supervisory system - eg. running under **Linux** the interactions will be considerably simpler. The packet handling will have to be implemented on the supervisory system.

- In order to facilitate data analysis, the samples received are saved to a file in a standard format such as **CSV**.

- We begin an attempt to implement a diagnostic interface for I2C networks.

- For this projectlet, yet another sensor in this case an ambient light sensor is added to our **I2C** interface library.

- As our first foray into digital signal processing, we apply a simple ***moving average*** filter to the signals in combination with a higher sampling rate. 

## The sensor

For this project, we adopt a [light sensor](https://www.amazon.com/dp/B083KM51DF?ref=ppx_yo2ov_dt_b_fed_asin_title). The sensor measures the ambient light visible and IR providing the [illuminance](https://en.wikipedia.org/wiki/Lux). The raw feedback can be easily converted to SI units (**lux**) or $$lumens\  per \ meter^2$$. Testing involves shining flashlights and adjusting the ambient light by some means. With the percentage of IR provided, the plots can be very illustrative.

### Digital interface

The board we have chosen features a now familiar I2C interface and is integrated with the board as illustrated:

```
          STM32F4 DISCOVERY BOARD
       +----------------------------+
       |                            |
       |       STM32F407VGT6        |
       |                            |
       |    +------------------+    |
       |    |                  |    |
       |    |      I2C3        |    |
       |    |                  |    |
       |    +----+--------+----+    |
       |         |        |         |
       |       PA8       PC9        |
       |       SCL       SDA        |
       |                            |
       +---------|--------|---------+
                 |        |
                 |        |
          I2C3 SCL        I2C3 SDA
                 |        |
       +---------|--------|---------+
       |         |        |         |
       |     CQRobot TSL2591FN      |
       |                            |
       |    +------------------+    |
       |    |                  |    |
       |    |   TSL2591 Light  |    |
       |    |     Sensor       |    |
       |    |                  |    |
       |    +------------------+    |
       |                            |
       |  VCC <------ 3.3V          |
       |  GND <------ GND           |
       |  SCL <------ I2C3 SCL      |
       |  SDA <------ I2C3 SDA      |
       |  INT ------> Optional GPIO |
       +----------------------------+
```

### Stimulation and testing

Ambient light in a laboratory environment is easily measured with this sensor. We also use other bright light sources such as a flash light to observe that the sensor does responds accordingly.

In real application systems, of course there will be a comparison to a "golden" measurement to validate the feedback.

## Setpoints transfer from the supervisory

### Time distribution

The significant thrust of this projectlet is to periodically update the clock from the supervisory system. All systems will experience certain amount of drift and in a **system** all the components need to agree on the **time** without which diagnosing, troubleshooting will be impossible. Most office systems and devices will be part of an [Network Time Protocol](https://en.wikipedia.org/wiki/Network_Time_Protocol) scheme to adjust their time periodically to agree with a global standard. In the case of more sophisticated systems like the [global positioning system](https://en.wikipedia.org/wiki/Global_Positioning_System) rely on a synchronization mechanism without which **GPS** cannot function at all.

In this projectlet, the binary logging system being bidirectional is enhanced to periodially transmit the current time from a supervisory system. Presumably the supervisor is part of an **NTP** scheme thus providing a clock source for the microcontroller.

{{< include ../.codemd/updclock.md >}}

### Application setpoints

Typical systems will need to configure the sensors and/or actuators per user needs which will be similarly transmitted from the supervisory system. In this projectlet this is not utilized.

## Data Acquisition for Analysis

The sensor provides the raw feedback for the illuminance and the ratio of Infra Red. The values then are converted to SI units and packed into a **nanoprotobuf** packet for binary transmission to the supervisory system. In this project the data acquisition is still very slow at 1Hz. An alternate project acquires a 0.2 Hz cadence but transmits a filtered (moving average) value. The goal of the filter is to account for noise and thus smooth out the values.

### Supervisory support

The firmware transmits a text freeform log as well as the sensor data log in two different USART channels. The utility capture from the projectlet ***03_logs*** is adequate for capturing the text logs. The binary logs are captured and interpreted with:

#### light

This is a simple utility that interacts with a brute force serial port interface that simply unpacks the **nanoprotobuf** formatted data and prints out the illuminance and the percentage of IR as reported by the sensor.

{{< include ../.codemd/tempunpack.md >}}

#### leanlight

Despite its name, this utility incorporates the serial port channel refactored from the embedded implementation with the package **pkts** and thus is more comprehensive. With an auxilary **task** distributing the clock value periodically and the main task performing the reception of the sensor feedback and generating **CSV** files that can be analyzed using **Julia**.

{{< include ../.codemd/timeupdper.md >}}

## Logs and Data

### Text logs with timestamp

The firmware sends out logs as well as the actual signal data. A fragment of logs in text, entirely generated by the firmware:

```
14:45:32   -I-   [Lightf]  TSL2591 Read Status OK value Ch0= 3295 Ch1= 758 Lux= 1.59395E+02 IR ratio= 2.30046E-01
14:45:32   -I-   [Lightf]  Light packed  38
14:45:43   -I-   [Lightf]  TSL2591 Read Status OK value Ch0= 3294 Ch1= 757 Lux= 1.59444E+02 IR ratio= 2.29812E-01
14:45:43   -I-   [Lightf]  Light packed  38
14:44:59   -I-   [servic]  Unpacked Message Type : 81 Length 0d
14:45:09   -I-   [Lightf]  TSL2591 Read Status OK value Ch0= 3285 Ch1= 757 Lux= 1.58748E+02 IR ratio= 2.30441E-01
14:45:09   -I-   [Lightf]  Light packed  38
---------
15:51:16   -I-   [Lightf]  TSL2591 Read Status OK value Ch0= 1255 Ch1= 335 Lux= 5.50329E+01 IR ratio= 2.66932E-01
15:51:16   -I-   [Lightf]  Light packed  38
15:51:01   -I-   [servic]  Unpacked Message Type : 81 Length 0d
15:51:01   -I-   [Lightf]  TSL2591 Read Status OK value Ch0= 442 Ch1= 111 Lux= 2.02266E+01 IR ratio= 2.51131E-01
15:51:01   -I-   [Lightf]  Light packed  37
15:51:01   -I-   [Lightf]  TSL2591 Read Status OK value Ch0= 197 Ch1= 46 Lux= 9.44448E+00 IR ratio= 2.33503E-01
```

The log shows the receipt of the time update message from the host (type 0x81) periodically. In addition we see
the timestamp jumping after unpacking the time message. This confirms that the microcontroller clock drifts over time in fact considerably. The host in this case a Linux system is an NTP client periodically updating its clock!

### Luminance and Infra Red components

The data captured and plotted:

- The first represents an office, laboratory environment with a typical change in ambient lights. Perhaps this can be inferred as a human entering and leaving the room and perhaps resulting in some action tied to such events.
- 
![NormalLab](lightlog.png)

- In the following scenario, external flashlights were used to stimulate the ambient light - focusing directly on the sensor.
- 
![Flashlight](lightlog_flashlight.png)

- Finally the following represents a dark ambience. We notice that the luminance is rather low. The IR component is comparable - in fact higher than the visible spectrum.

![Darkness](lightlog_dark.png)
