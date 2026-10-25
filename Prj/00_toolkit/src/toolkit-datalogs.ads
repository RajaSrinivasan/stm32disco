with Ada.Interrupts;   use Ada.Interrupts;
with System;           use System;
with STM32.USARTs;     use STM32.USARTs;
with toolkit.messages; use Toolkit.messages;

package toolkit.datalogs is
   pragma SPARK_Mode (Off);

   pragma Elaborate_Body;
   protected Logger is
      -- Application interface. Enables different tasks to send datalogs without
      -- interfering with each other. The entry serializes the access to this
      -- object or facility
      entry Send (Msg : not null toolkit.messages.BufferPtr);
      entry Get (msg : out toolkit.messages.BufferPtr);
   private
      nxtmsg : toolkit.messages.BufferPtr;
      available : boolean := false;
   end Logger;

   task type Sender_Service;
   task type Receiver_Service;

   procedure SetProcessor( proc : toolkit.messages.Message_Processor );
end toolkit.datalogs;
