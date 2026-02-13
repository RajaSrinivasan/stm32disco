# Logger

This project builds upon the **blinker** project - for the [*STM32F4-Discovery*](file:///home/srinivasan/Downloads/um1472-discovery-kit-with-stm32f407vg-mcu-stmicroelectronics.pdf).

Major features of this project are:
- Utilization and use of the **USART_1** device for generating logs
- Utilization of the onboard **RTC** to maintain a time of day clock
- Utilization of the built-in **random number** generator

A simple application to illustrate the above serves as the driver.

## Serial Port Output

A few **USART** devices are supported by the hardware. In this application one of them **USART_1** is used for log output. Though the device is capable of supporting input it is not used in this application. The GPIO pins are attached to a host - typically via USB interface and handled with a tool such as **PuTTy**.

## Realtime Clock

We initialize the real time clock and provide a standard default date and time. Time is retrieved directly from the **RTC** device periodically. The log subsystem retrieves the time and printed out for each application log line.

## Random Number Generator

The board *STM32F4 Discovery* features a built in Random Number generator. In this application, a random number is retrieved and inspected for odd/even and then sent to the log.

