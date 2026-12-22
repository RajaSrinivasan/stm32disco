with Ada.Interrupts;       use Ada.Interrupts;
with Ada.Interrupts.Names; use Ada.Interrupts.Names;
with System;               use System;

with STM32.Device; use STM32.Device;

with Serial_IO.Nonblocking;

with Serial_Io;

package toolkit.cli is
   pragma SPARK_Mode (Off);
   -- pragma Elaborate_Body;
   --  the USART selection is arbitrary but the AF number and the pins must
   --  be those required by that USART
   Peripheral_cli : constant Serial_IO.Peripheral_Descriptor :=
     (Transceiver    => USART_1'Access,
      Transceiver_AF => GPIO_AF_USART1_7,
      Tx_Pin         => PB6,
      Rx_Pin         => PB7);

   COM_cli :
     Serial_Io.Nonblocking.Serial_Port
       (Device => Peripheral_cli.Transceiver,
        IRQ => USART1_Interrupt,
        IRQ_Priority => Interrupt_Priority'Last);
   procedure New_Line;
   procedure Put (This : String);
   procedure Put_Line (This : String);

   procedure Initialize;
   task type Service_Type;
   --  Reads a line from USART1 and dispatches it with toolkit.cli.cmd.Execute.
   --  Built-in commands run first. A project adds its own commands with
   --  toolkit.cli.cmd.Register; see that package for the action procedure
   --  signature and an example. with toolkit.services starts this task.

end toolkit.cli;
