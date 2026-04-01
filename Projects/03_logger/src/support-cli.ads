with Ada.Interrupts;        use Ada.Interrupts;
with Ada.Interrupts.Names;  use Ada.Interrupts.Names;
with System;                use System;

with STM32.Device;          use STM32.Device;

with Serial_IO.Nonblocking;

use Serial_IO;
package support.cli is
   pragma Elaborate_Body;
    --  the USART selection is arbitrary but the AF number and the pins must
   --  be those required by that USART
   Peripheral_cli : constant Serial_IO.Peripheral_Descriptor :=
                  (Transceiver    => USART_1'Access,
                   Transceiver_AF => GPIO_AF_USART1_7,
                   Tx_Pin         => PB6,
                   Rx_Pin         => PB7);

   COM_cli : Nonblocking.Serial_Port (Device       => Peripheral_cli.Transceiver,
                                      IRQ          => USART1_Interrupt,
                                      IRQ_Priority => Interrupt_Priority'Last);



   function  Receive return String ;
   procedure Send (This : String);

end support.cli;
