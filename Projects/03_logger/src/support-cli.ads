package support.cli is
   pragma Elaborate_Body;
   -- PA9/PA10 (USART1)   
   function  Receive return String ;
   procedure Send (This : String);
end support.cli;
