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

## Data Acquisition for Analysis

The sensor provides the raw feedback for the illuminance and the ratio of Infra Red. The values then are converted to SI units and packed into a **nanoprotobuf** packet for binary transmission to the supervisory system. In this project the data acquisition is still very slow at 1Hz. An alternate project acquires a 0.2 Hz cadence but transmits a filtered (moving average) value. The goal of the filter is to account for noise and thus smooth out the values.

