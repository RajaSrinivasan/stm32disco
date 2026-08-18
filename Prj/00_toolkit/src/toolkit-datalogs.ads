
with Ada.Interrupts;  use Ada.Interrupts;
with System;          use System;
with STM32.USARTs; use STM32.USARTs;
with toolkit.messages ; use Toolkit.messages ;

package toolkit.datalogs is

   pragma Elaborate_Body;
   protected Logger
     --with Priority => System.Priority'Last
   is
      -- Application interface. Enables different tasks to send datalogs without
      -- interfering with each other. The entry serializes the access to this
      -- object or facility
      Entry Send(Msg : not null toolkit.messages.BufferPtr);
      Entry Get(msg : out toolkit.messages.BufferPtr);
   private
      nxtmsg : toolkit.messages.BufferPtr ;
      available : boolean := false ;
   end Logger;
  
   task type Sender_Service;
   task type Receiver_Service;
   
end toolkit.datalogs ;