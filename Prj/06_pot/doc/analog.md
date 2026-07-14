# Analog world

```
This chapter is based on the projectlet:

- 06_pot

```

## Projectlet Goals

We leave the **comfortable** digital world and wander into **analog** territory in this projectlet, particularly analog to digital conversion. Our board features 3 distinct **Analog to Digital Converter**s. We start our exploration of ADCs with the onboard analog sensors that are wired to be digitized in the application **analogob** :

- VBat - Battery voltage. In the discovery board used in these examples, there is no battery and instead wired to the 5V rail.
- Temperature - Internal temperature. Not to be confused with the board temperature this is an internal die temperature!

Leveraging the ability to digitize input from GPIO pins, two different applications are also included.

**batt** - for battery testing - coin cells and other batteries to see the voltage they actually deliver. For a given battery of course the voltage should be relatively stable though ***leaking*** over long periods.

**pot** - a **potentiometer** or a voltage divider which can be manually adjusted to see varying voltage outputs.

### Setup the conversions

Typical ADCs including ours are quite configurable. In these projects the following conservative configuration is used:

{{< include ../.codemd/adcbeg.md >}}

**ADC_1** component is first enabled and then configured. We are asking for 12 bits conversion to be delivered **Right_Aligned** which is another way of indicating **Little Endian**.

Needless to say the 12 bits of resolution is highly application dependent and definitely overkill for the simple applications in this projectlet. 

{{< include ../.codemd/adcchan.md >}}

The fragment above setups the ADC to convert 2 analog values the VBat and Temperature - each indicated by their channel number. Specifically we budget a conservative 480 Cycles to digitize these quantities. Once again, depending on the input stage, a lower number of cycles may well be adequate. This of course determines the time required for the conversion to be complete hence impacting the throughput. 

### Interpreting the ADC output

The ADC outputs an integer - of width 12 bits in the above examples - which requires a translation to the physical units. In the case of VBat, we are looking to translate the results into a voltage whereas in the case of the temperature a translation to Centigrade or Fahrenheit is desired. The conversion is a fairly straight forward linear interpolation:


{{< include ../.codemd/vbatval.md >}}

The fragment above shows a few assumptions such as what is the **reference** voltage, minimum and maximum voltage levels of the input and so on. In particular for VBat, the internal details of the board design are incorporated in this calculation.

{{< include ../.codemd/tempval.md >}}

Temperature measurements require a few assumptions similar to the above. Prior calibration yields specific mapping of temperatures to raw counts and provides the interpolation equations.

### Measurement Accuracy

Precision and accuracy are critical parameters to understand in the conversion process. The linear interpolation of the digital output resulting in a **floating point** result is a little misleading. As shown in the following fragment **Temperature_Type** is declared to align better with the measurement results. This **fixed** data type - unique feature of **Ada** used appropriately in all the related algorithms will lead to reliable results.

{{< include ../.codemd/tempfixed.md >}}

Floating point operations are quite expensive in terms of cycles and has not been an inherent feature of embedded microcontrollers till recently. Still it might be wise to minimize reliance on floating point - in particular where convergence of algorithms is critical. Fixed point whereby internall computations are done in Integer should be evaluated in such contexts.  Support for fixed point is available natively in **Ada**.
 
### Experimental Setup and Results

#### Onboard sensors - VBat & Temperature

These require no physical setup. At a desired periodicity, the ADC is **read** for the channels which were setup, in the original order:

{{< include ../.codemd/readtemp.md >}}

The ADL does provide abstractions for most of the ADC operation; still need access to some configuration registers made accessible by **STM32.SVD_ADC**. The specifics are peculiar to the STM32 and outside the scope of this discussion. Reading of the VBat and VTemp have to be done in sequence since while the ADC was setup we provided 2 connections in that order.

```
00:14:50 -I- [sensor] :  VBat=  1390 VBatF=  4.4 Temp=  1056 TempF=  61.3
00:15:00 -I- [sensor] :  VBat=  1418 VBatF=  4.5 Temp=  1058 TempF=  62.0
00:15:11 -I- [sensor] :  VBat=  1389 VBatF=  4.4 Temp=  1058 TempF=  62.0
00:15:21 -I- [sensor] :  VBat=  1396 VBatF=  4.4 Temp=  1058 TempF=  62.0
00:15:31 -I- [sensor] :  VBat=  1394 VBatF=  4.4 Temp=  1062 TempF=  63.3
00:15:42 -I- [sensor] :  VBat=  1392 VBatF=  4.4 Temp=  1060 TempF=  62.6
00:15:52 -I- [sensor] :  VBat=  1395 VBatF=  4.4 Temp=  1056 TempF=  61.3
00:16:02 -I- [sensor] :  VBat=  1414 VBatF=  4.5 Temp=  1062 TempF=  63.3
```

The above log is a fragment generated by **sensorob**.

#### Battery Testing

Battery voltage testing requires a physical setup and a GPIO pin for this function.
 
![AA battery](AA battery test.png)

The battery voltage may be more or less stable but over a long time, the terminal voltage will be lower and will probably eventually go to 0 Volts.

```
amazon basics AA battery (Battery daddy setup)
01:01:39 -I- [batt  ] :  batv=  2068 batvF=  1.6
01:01:40 -I- [batt  ] :  batv=  2074 batvF=  1.6
01:01:41 -I- [batt  ] :  batv=  2074 batvF=  1.6
01:01:42 -I- [batt  ] :  batv=  2072 batvF=  1.6
01:01:43 -I- [batt  ] :  batv=  2080 batvF=  1.6
01:01:44 -I- [batt  ] :  batv=  2072 batvF=  1.6
01:01:45 -I- [batt  ] :  batv=  2066 batvF=  1.6
01:01:46 -I- [batt  ] :  batv=  2076 batvF=  1.6
01:01:47 -I- [batt  ] :  batv=  2074 batvF=  1.6
01:01:48 -I- [batt  ] :  batv=  2066 batvF=  1.6
```

The voltage while stable is misleading. The battery holder arrangement was not the most robust. No factory calibration of the ADC was used in the above. The assumptions we made to compute the interpolation equation are also somewhat arbitrary and approximate.

#### Potentiometer

A potentiometer is a little more interesting. With the ability to move the tap, it is easy to see the ADC responding with a range of values - not just a static value. 

![Potentiometer](potentio1.png)

#### Fader

Even more interesting is to generate a varying voltage to feed into the ADC. To achieve this, it is straightforward to use an [**Arduino UNO**](https://www.arduino.cc/). In this case we adapt the ***fader*** example adding a capacitor to smooth out the variations - thus generating a stable voltage. The ADC pin is now connected to this output.

![Fader driver](faderdriver.png)

And now the application reads a varying voltage and plotting the voltages yields:

![LED Fader](fader1.png)

Please note that the fader operates with 30 millisecond gap while the digitizer operates at 1 Hz.

## Development Insights

Analog to Digital conversion is perhaps the most critical component of any embedded system. The challenge of dealing with the physics (or any other natural phenomena) starts with sensing and converting the result to a digital form. While most development kits incorporate an ADC, production devices will need a higher quality converter. Sampling rate, compensation for ambient temperature, dealing with supply voltage jitter are some of the challenges that will determine the success of the device - leading to the choice of specialized ADCs.

Sampling the ambient room temperature for example may be reasonable at 1Hz or even slower for a residential thermostat. An EKG on the other hand will benefit from higher sample rates say 1KHz in order to truly represent the physiology. Similar arguments may lead to a 24 bit width digitization for the latter while 8 bits may be sufficient for the temperature.

It is also likely that an external ADC will provide an I2C or SPI interface leaving the microcontroller free from the numerous low level details. 
