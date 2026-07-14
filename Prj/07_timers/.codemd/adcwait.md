```{.ada .bg-beige #lst-patterns lst-cap="Wait for timer"}
File : sensorsob.adb

0048 |    loop
0049 |       Ada.Synchronous_Task_Control.Suspend_Until_True (cb.TimeToReadSensors);
0050 |       toolkit.adc.Read (VBat, Temp);
0051 |       VBatf := toolkit.adc.Raw_To_Volts_Vbat (VBat);
0052 |       TempF := toolkit.adc.Raw_To_Celsius (Temp);
0053 |       toolkit.logs.logger.Put_Line
0054 |         (" VBat= "
0055 |          & VBat'Image
0056 |          & " VBatF= "
0057 |          & VBatF'Image
0058 |          & " Temp= "
0059 |          & Temp'Image
0060 |          & " TempF= "
0061 |          & TempF'Image,
0062 |          source => myname);
0063 |    end loop;
```
