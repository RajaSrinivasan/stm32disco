```{.ada .bg-beige #lst-patterns lst-cap="External LED specification"}

File : status.ads

0006 | package status is
0007 |    LED : STM32.Board.User_LED renames STM32.Device.PC1 ;
0008 |    procedure Initialize( dev : in out STM32.Board.User_LED);
0009 |    procedure Toggle( dev : in out STM32.Board.User_LED) ;
0010 | end status ;
```
