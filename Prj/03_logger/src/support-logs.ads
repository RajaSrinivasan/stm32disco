with Ada.Interrupts;        use Ada.Interrupts;
with Ada.Interrupts.Names;  use Ada.Interrupts.Names;
with System;                use System;

with STM32.Device;          use STM32.Device;

with Serial_IO.Nonblocking;

use Serial_IO;

package support.logs is

   Peripheral_logs : constant Serial_IO.Peripheral_Descriptor :=
      (Transceiver    => USART_2'Access,
      Transceiver_AF => GPIO_AF_USART2_7,
      Tx_Pin         => PA2,
      Rx_Pin         => PA3);

   COM_logs : Nonblocking.Serial_Port
      (Device       => Peripheral_logs.Transceiver,
      IRQ          => USART2_Interrupt,
      IRQ_Priority => Interrupt_Priority'Last);

   procedure Put (This : String);
   procedure Put_Line (This : String);
   procedure New_Line ;
   
end support.logs;
