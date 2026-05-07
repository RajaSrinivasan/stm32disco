# Analog world

```
This chapter is based on the projectlet:

- 06_pot

```

## Projectlet Goals

We leave the **comfortable** digital world and wander into **analog** territory in this projectlet. To get familiar with the onboard **Analog to Digital Converter** we start our exploration with the onboard analog sensors that are wired to be digitized:

- VRef - Reference voltage. 
- VBat - Battery voltage. In the discovery board used in these examples, there is no battery and instead wired to the 5V rail.
- Temperature - Internal temperature. Definitely not the average board temperature.

In addition we will experiment with other measurements:

- battery testing - coin cells and other batteries to see the voltage they actually deliver
- a **potentiometer** that is basically a voltage divider.

## Development Insights

### Variations, noise

### Clocks and drift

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
