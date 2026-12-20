# Motor — STM32F407VG Discovery Ada control-systems test bench

Plan for a closed-loop DC-motor PID rig on the STM32F407VG Discovery, written
in Ada (`Ada_Drivers_Library`). The MacBook builds and flashes over ST-LINK,
and a 3.3 V USB-UART adapter streams CSV telemetry for step-response plots.

The **core** path is one 12 V gearmotor with an AB Hall encoder, a TB6612FNG
H-bridge, a 1 kHz Ada control loop, hardware quadrature on TIM3, and USART2
telemetry. **Optional** modules add a buck rail plus an analog-feedback servo,
a 28BYJ-48 stepper, or an STS3215 serial-bus servo.

## 1. System architecture

Solid arrows are the core rig. Dashed arrows are optional expansions.

```mermaid
flowchart LR
    MAC["MacBook (Alire / Ada + Plotter)"]
    PSU["12V 2A Supply w/ Switch [CORE]"]
    BUCK["LM2596 Buck 12V→5V/7.4V [OPTIONAL]"]

    subgraph MCU["STM32F407VG Discovery (Owned)"]
        LOOP["Ada Control Loop (1 kHz)"]
        TIM1["TIM1_CH1 PWM (PE9) + Dir (PE10-12)"]
        TIM3["TIM3 HW Encoder (PB4, PB5)"]
        UART2["USART2 Telemetry (PA2, PA3)"]
        OPT_IO["Optional I/O: PE13 PWM + PA1 ADC / PD0-3 / PD8 UART3"]
    end

    USB_TTL["CP2102 USB-C UART 3.3V [CORE]"]
    DRV["TB6612FNG Dual H-Bridge [CORE]"]
    MOT["12V Gearmotor + AB Hall Encoder [CORE]"]

    SERVO["Analog Feedback Servo [OPTIONAL A]"]
    STEP["28BYJ-48 Stepper + ULN2003 [OPTIONAL B]"]
    SMART["STS3215 Serial Bus Servo [OPTIONAL C]"]

    MAC <-->|"ST-LINK USB (Flash/Debug)"| MCU
    UART2 <--> USB_TTL <-->|"CSV Telemetry"| MAC

    PSU -->|"12V VM"| DRV
    TIM1 -->|"3.3V PWM + Dir"| DRV
    DRV -->|"12V Motor Drive"| MOT
    MOT -->|"3.3V AB Quadrature"| TIM3

    PSU -.->|"12V In"| BUCK
    BUCK -.->|"5V Rail"| SERVO
    BUCK -.->|"5V Rail"| STEP
    BUCK -.->|"7.4V Rail"| SMART
    OPT_IO -.->|"50Hz PWM / ADC Feedback"| SERVO
    OPT_IO -.->|"4-Pin Step Sequence"| STEP
    OPT_IO -.->|"Half-Duplex UART"| SMART
```

| Block | Role |
|-------|------|
| MacBook (Alire / Ada + plotter) | Build, flash, debug, and plot `time_ms, setpoint, measured, pwm_duty` |
| STM32F407VG Discovery | 1 kHz Ada control loop, TIM1 PWM, TIM3 encoder, USART2 telemetry |
| 12 V 2 A supply with switch | Motor `VM` rail and a quick cut-off |
| TB6612FNG | Dual H-bridge; core uses channel A |
| 12 V gearmotor + AB Hall encoder | Closed-loop DC plant |
| CP2102 USB-C UART (3.3 V) | CSV telemetry to the MacBook |
| LM2596 buck (optional) | 12 V → 5 V or 7.4 V for optional actuators |
| Optional A / B / C | Analog-feedback servo, stepper, serial-bus servo |

## 2. STM32F407VG Discovery pin map and wiring notes

Header numbers follow UM1472 (P1 left, P2 right). The Discovery is powered
over ST-LINK USB. Motor current comes from the 12 V supply, never from the
board 3 V rail.

### Common ground

Tie `GND` across the 12 V supply, TB6612FNG, optional buck converter, CP2102,
and STM32F407 Discovery.

### Core motor and encoder (Ada / `Ada_Drivers_Library`)

| Signal | Discovery pin | Header | Goes to | Notes |
|--------|---------------|--------|---------|-------|
| PWM | PE9 | P1-27 | TB6612FNG `PWMA` | `TIM1_CH1`, AF1, 3.3 V |
| Direction A | PE10 | P1-28 | TB6612FNG `AIN1` | GPIO |
| Direction B | PE11 | P1-29 | TB6612FNG `AIN2` | GPIO |
| Standby | PE12 | P1-30 | TB6612FNG `STBY` | GPIO; drive high to enable the bridge |
| Encoder A | PB4 | P2-25 | Hall encoder `A` | `TIM3_CH1`, AF2, hardware quadrature |
| Encoder B | PB5 | P2-26 | Hall encoder `B` | `TIM3_CH2`, AF2, hardware quadrature |
| Encoder supply | 3V | P2-5 / P2-6 | Hall encoder VCC | 3.3 V–5 V encoder; use the Discovery `3V` rail |
| Motor power | — | — | TB6612FNG `VM` | 12 V from the supply, through the inline switch |
| Ground | GND | P1-49 | All module grounds | Common ground |

This map avoids conflicts with the onboard LEDs (`PD12`–`PD15`), the user
button (`PA0`), and the `SPI2` SD-card pins (`PB12`–`PB15`).

`PB4` is `NJTRST` after reset. Keep ST-LINK in SWD-only mode so TIM3 can use
`PB4`/`PB5` as encoder inputs.

### Telemetry

| Signal | Discovery pin | Header | Goes to | Notes |
|--------|---------------|--------|---------|-------|
| USART2 TX | PA2 | P1-14 | CP2102 RXD | AF7; CSV to the MacBook |
| USART2 RX | PA3 | P1-13 | CP2102 TXD | AF7 |
| Ground | GND | P1-49 | CP2102 GND | Adapter is USB-powered; leave its 5 V pin unused |

Stream CSV (`time_ms, setpoint, measured, pwm_duty`) over the 3.3 V CP2102
USB-C UART adapter for step-response plotting on the MacBook. Use 3.3 V logic
on PA2/PA3.

### Optional expansions

Optional actuators share the core ground. Power them from the LM2596 buck,
not from the Discovery 3 V pin.

#### Optional A — analog feedback servo

| Signal | Discovery pin | Header | Goes to | Notes |
|--------|---------------|--------|---------|-------|
| Servo PWM | PE13 | P1-31 | Servo signal | `TIM1_CH3`, 50 Hz |
| Feedback ADC | PA1 | P1-11 | Divider output | `ADC1_IN1` |
| Servo supply | — | — | Servo V+ | 5 V from the buck |

Take the servo's white potentiometer feedback wire through a resistive voltage
divider (for example 10 kΩ / 20 kΩ) so the 0–5 V wiper stays within 0–3.3 V
at `PA1`.

#### Optional B — 28BYJ-48 stepper + ULN2003

| Signal | Discovery pin | Header | Goes to | Notes |
|--------|---------------|--------|---------|-------|
| Step IN1 | PD0 | P2-36 | ULN2003 `IN1` | GPIO |
| Step IN2 | PD1 | P2-33 | ULN2003 `IN2` | GPIO |
| Step IN3 | PD2 | P2-34 | ULN2003 `IN3` | GPIO |
| Step IN4 | PD3 | P2-31 | ULN2003 `IN4` | GPIO |
| Stepper supply | — | — | ULN2003 / motor | 5 V from the buck |

Four GPIOs drive `IN1`–`IN4` for open-loop trapezoidal / S-curve motion
profiling. In this repository, `05_button` uses `PD0` for an external push
button; do not wire that button while Optional B is connected.

#### Optional C — STS3215 serial bus servo

| Signal | Discovery pin | Header | Goes to | Notes |
|--------|---------------|--------|---------|-------|
| Half-duplex UART | PD8 | P1-40 | STS3215 data | `USART3` TX, single-wire |
| Servo supply | — | — | STS3215 V+ | 7.4 V from the buck |

`PD8` (`USART3` half-duplex single-wire UART) supports multi-servo addressing
and 12-bit magnetic position/speed/load telemetry. In this repository, attic
SPI weather builds used `PD8` as a BME280 chip-select; leave that wiring off
while Optional C is connected.

## 3. Parts list (Amazon and Adafruit, prices verified Dec 20, 2026)

### Core closed-loop PID rig

| Part | Role | Vendor | Price | Link |
|------|------|--------|-------|------|
| STM32F407VG Discovery | Controller (Ada / `Ada_Drivers_Library`) | Already owned | — | — |
| NULLLAB DC 12V 100RPM Gear Motor w/ Dual-Channel AB Hall Encoder (1:32, 12 PPR, 3.3V–5V) | Closed-loop DC motor plant | Amazon | $7.49 | https://www.amazon.com/dp/B0H36WDR3P |
| Adafruit TB6612 1.2A DC/Stepper Motor Driver Breakout | Dual H-bridge motor driver | Amazon | $13.16 | https://www.amazon.com/dp/B00VY32VU4 |
| LightingWill 12V 2A Power Supply w/ Inline On/Off Switch & 5.5×2.1mm Female Barrel Connector | 12V motor power rail + quick cut-off switch | Amazon | $8.85 | https://www.amazon.com/dp/B087CS6NHV |
| SEENGREAT CP2102 USB-C to UART TTL Serial Adapter (3.3V/5V switchable) | MacBook telemetry logging | Amazon | $9.98 | https://www.amazon.com/dp/B0DGFYQTGH |
| KELEXIC 830-Point Breadboard + M-M/M-F/F-F Dupont & Jumper Wire Kit *(skip if already owned)* | Prototyping & Discovery header wiring | Amazon | $15.99 | https://www.amazon.com/dp/B0H2F7Z6D5 |

- Core subtotal: ~$39.48 (without breadboard/wires) or ~$55.47 (with breadboard/wires).
- Budget driver note: MusRock 3-Pack TB6612FNG is also available on Amazon at $9.99: https://www.amazon.com/dp/B0FR99GVDZ.

### Optional expansion modules

| Part | Role | Vendor | Price | Link |
|------|------|--------|-------|------|
| Aokin 2-Pack LM2596 Adjustable DC-DC Buck Converter w/ LED Voltmeter & Screw Terminals | Steps 12V rail down to 5V or 7.4V for optional actuators | Amazon | $5.99 | https://www.amazon.com/dp/B07L915WKX |
| Adafruit Analog Feedback Standard-Size Servo (#1404) | **Optional A:** ADC-feedback position control loop | Adafruit | $14.95 | https://www.adafruit.com/product/1404 |
| GODIYMODULES 2-Pack 28BYJ-48 5V Stepper Motor + ULN2003 Driver Board | **Optional B:** Open-loop trapezoidal / S-curve trajectory profiling | Amazon | $6.98 | https://www.amazon.com/dp/B0F8M4BB18 |
| FXDLSERVO 14.4kg.cm STS3215 7.4V Serial Bus Servo (12-bit 360° magnetic encoder) | **Optional C:** Half-duplex UART bus & smart servo telemetry | Amazon | $25.99 | https://www.amazon.com/dp/B0H74JJRYS |
