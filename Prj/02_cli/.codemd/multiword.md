```{.ada .bg-beige #lst-patterns lst-cap="Multiword commands and dispatch"}

File : cmd.adb

0128 |       Split ( cmdline , work , strfrom , strto ) ;      
0129 |       if strfrom > cmdline'last 
0130 |       then
0131 |          New_Line ;
0132 |          terminal.Send("which LED?");
0133 |          New_Line ;
0134 |          return ;
0135 |       end if ;
0136 | 
0137 |       if cmdline( strfrom .. strto ) = "blue" then
0138 |          stm32.GPIO.Toggle( BLUE_LED ) ;
0139 |       elsif cmdline( strfrom .. strto ) = "red" then
0140 |          stm32.GPIO.Toggle( RED_LED ) ;
0141 |       elsif cmdline( strfrom .. strto ) = "green" then 
0142 |          stm32.GPIO.Toggle( GREEN_LED ) ;
0143 |       elsif cmdline( strfrom .. strto ) = "orange" then
0144 |          stm32.GPIO.Toggle( orange_LED ) ;
0145 |       elsif cmdline( strfrom .. strto ) = "ext" then
0146 |          stm32.GPIO.Toggle( support.led.status_led ) ;
```
