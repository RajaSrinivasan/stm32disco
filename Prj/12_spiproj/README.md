# 12_spiproj - weather monitor on SPI2

Migrated from the standalone [spiproj](https://github.com/RajaSrinivasan/spiproj)
repository (work item #16). A BME280 and a microSD card share SPI2. Every 10
seconds the BME280 is sampled and the sample is

* logged as text through `toolkit.logs` (USART2, PA2 TX / PA3 RX, 115200)
* appended to `WEATHER.CSV` on the card (`SD_Log`, Ada_Drivers_Library `File_IO` / FAT)
* sent as a nanopb `Weather` record through `toolkit.datalogs` (USART3, PB10 TX /
  PB11 RX, 115200) as message type `Toolkit.Packets.msg_Weather` (16#31#)

The Linux companion `98_Utils/12_spiproj` decodes the records, writes them to a
CSV file and keeps the board RTC in step by sending `Msg_DateTime`.

## Wiring

| Signal     | Pin  | Notes |
|------------|------|-------|
| SPI2 SCK   | PB13 | AF5 |
| SPI2 MISO  | PB14 | AF5, 10k pull-up |
| SPI2 MOSI  | PB15 | AF5 |
| microSD CS | PB12 | push-pull, idle high, 10k pull-up |
| BME280 CS  | PD8  | push-pull, idle high, 10k pull-up. **Was PB11 in spiproj**: PB11 is USART3 RX for the binary log here |

Both breakouts run from 3.3 V.

## Packages

* `SPI_Bus`, `SD_SPI`, `SD_Volume`, `BME280` - drivers carried over from spiproj
* `SD_Log` - mount the card and append rows to `WEATHER.CSV`
* `Weather_Sample` - a sample as scaled integers and its CSV / text forms
* `getset` + `c_src/shim.c` - nanopb pack / unpack (`SetWeather`, `GetWeather`,
  `SetTimestamp`, `GetTimestamp`), shared with the host companion
* `services` - handles `Msg_DateTime` from the host (sets the RTC)

## Build

```sh
source ../../setup.sh          # TOP, PRJ, NANOPBDIR ...
(cd messages ; source build.sh) # regenerate c_src/weather.pb.[ch]
alr build
./flash.sh
```

## Not carried over (yet)

* the SD `bootstrap` bootloader and the split flash layout
* the periodic flash CRC (`HASH` lines)
