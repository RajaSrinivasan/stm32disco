package toolkit.led.health is
   health_blinker : LED_Blinker (new spec_type'(led => STM32.Board.Green_LED , On_Time => 0.5, Off_Time => 0.5)) ;
end toolkit.led.health ;