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

Needless to say the 12 bits of resolution is highly application dependent and definitely overkill for the simple applications in this projectlet. 

### Interpreting the ADC output

The ADC outputs an integer - of width 12 bits in the above examples - which requires a translation to the physical units. In the case of VBat, we are looking to translate the results into a voltage whereas in the case of the temperature a translation to Centigrade or Fahrenheit is desired. The conversion is a fairly straight forward linear interpolation:


### Measurement Accuracy

Precision and accuracy are critical parameters to understand in the conversion process. The linear interpolation of the digital output resulting in a **floating point** result is a little misleading. As shown in the following fragment **Temperature_Type** is declared to align better with the measurement results. This **fixed** data type - unique feature of **Ada** used appropriately in all the related algorithms will lead to reliable results.

 
### Experimental Setup and Results

#### Onboard sensors - VBat & Temperature

These require no physical setup. At a desired periodicity, the ADC is **read** for the channels which were setup, in the original order:
