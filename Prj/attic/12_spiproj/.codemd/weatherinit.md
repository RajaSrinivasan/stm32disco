```{.ada .bg-beige #lst-patterns lst-cap="Bring up the BME280 and the SD card"}
File : weather.adb

0111 |    Initialize (Sensor, BME_Error);
0112 |    if BME_Error or else Get_Chip_ID (Sensor) /= Chip_ID (Expected_Chip_ID) then
0113 |       Log ("BME280 init failed. chip id "
0114 |            & Get_Chip_ID (Sensor)'Image, CRITICAL);
0115 |       Turn_On (Red_LED);
0116 |       loop
0117 |          delay until Clock + Period;
0118 |          Log ("BME280 not available", CRITICAL);
0119 |       end loop;
0120 |    end if;
0121 | 
0122 |    Set_Hum_Precision (Sensor, Standard_Resolution);
0123 |    Set_Temp_Precision (Sensor, Standard_Resolution);
0124 |    Set_Press_Precision (Sensor, Standard_Resolution);
0125 |    Set_Time_Standby (Sensor, 125.0);
0126 |    Set_Power_Mode (Sensor, Normal);
0127 |    Log ("BME280 ready");
0128 | 
0129 |    delay until Clock + Milliseconds (200);
0130 | 
0131 |    SD_Log.Initialize (SD_Status);
0132 |    if SD_Status = SD_Log.OK then
0133 |       Log ("SD card mounted. logging to " & SD_Log.Path);
0134 |    else
0135 |       Log ("SD card " & SD_Status'Image & ". logging to serial only", ERROR);
0136 |       Turn_On (Red_LED);
0137 |    end if;
```
