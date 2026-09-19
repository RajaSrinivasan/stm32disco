package toolkit.led.health is
   pragma SPARK_Mode (Off);
   green      : spec_ptr_type :=
     new spec_type'
       (led => STM32.Board.Green_LED, On_Time => 0.5, Off_Time => 0.5);
   green_task : LED_Blinker (green);

end toolkit.led.health;
