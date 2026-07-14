```{.ada .bg-beige #lst-patterns lst-cap="Callback Interface"}
File : cb.ads

0006 |    LED_Toggle_Count  : Integer := 0;
0007 |    procedure LED_Toggle_Callback (timerno : Integer);
0008 |    TimeToReadSensors : Ada.Synchronous_Task_Control.Suspension_Object;
0009 |    procedure SensorsOnboard_Callback (timerno : Integer);
```
