# Feature: CRC

## Primary features

- Use the hardware CRC calculator. It only deals with 32 bit words. So input is broken into words and the leftover bytes padded with 0's 
(Little Endian) and CRC computed.
- Simple test vectors are provided with the crc command. 
- crc <hex string> and
  crc "string" will calculate the crc

## Secondary Features
- support.cli utilizes non blocking serial i/o. helper introduced to have TX,RX pins are parameters
- support.logs utilize the same to generate text logs to a different set of pins

## Implementation notes
- STM32.CRC was faulty because it was not updating the register at the hardware address
