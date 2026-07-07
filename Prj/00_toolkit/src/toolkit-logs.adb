with Ada.Interrupts;       use Ada.Interrupts;
with Ada.Interrupts.Names; use Ada.Interrupts.Names;

with System;       use System;
with STM32.Board;  use STM32.Board;
with STM32.Device; use STM32.Device;
with STM32.GPIO;   use STM32.GPIO;

with Serial_IO;             use Serial_IO;
with Serial_IO.Nonblocking; use Serial_IO.Nonblocking;

with Message_Buffers; use Message_Buffers;

with toolkit.rtclsi;

package body toolkit.logs is

   Incoming        :
     aliased message_buffers.Message (Physical_Size => 4);  -- arbitrary size
   Outgoing        :
     aliased message_buffers.Message (Physical_Size => 160);  -- arbitrary size
   Peripheral_logs : constant Serial_IO.Peripheral_Descriptor :=
     (Transceiver    => USART_2'Access,
      Transceiver_AF => GPIO_AF_USART2_7,
      Tx_Pin         => PA2,
      Rx_Pin         => PA3);

   COM_logs :
     Nonblocking.Serial_Port
       (Device => Peripheral_logs.Transceiver,
        IRQ => USART2_Interrupt,
        IRQ_Priority => Interrupt_Priority'Last);

   procedure Initialize is
   begin
      Serial_IO.Initialize_Hardware (Peripheral_logs);
      Serial_IO.Configure (COM_logs.Device, Baud_Rate => 115_200);
   end Initialize;

   procedure Put (This : String) is
   begin
      Set (Outgoing, To => This);
      Send (COM_logs, Outgoing'Unchecked_Access);
      Outgoing.Await_Transmission_Complete;
   end Put;

   procedure New_Line is
   begin
      Put (crlf);
   end New_Line;

   procedure Put_Line (This : String) is
   begin
      Put (This);
      New_Line;
   end Put_Line;

   function Image (level : message_level_type) return String is
   begin
      case level is
         when CRITICAL =>
            return "-E-";

         when ERROR =>
            return "-E-";

         when WARNING =>
            return "-W-";

         when INFORMATIONAL =>
            return "-I-";

         when others =>
            return "Level " & level'Image;
      end case;
   end Image;

   Separator : Character := ' ';

   protected body Logger
     with Priority => System.Priority'Last
   is
      entry Put_Line
        (this     : String;
         level    : message_level_type := INFORMATIONAL;
         source   : Source_Name_Type := Default_Source_Name;
         fieldsep : Character := ' ')
        when payloadlen = 0
      is
      begin
         if not initialized then
            Initialize;
            initialized := True;
         end if;
         --  if payloadlen /= 0
         --  then
         --     return ;
         --  end if ;
         Separator := fieldsep;
         buffer (1 .. this'Length) := this;
         payloadlen := this'Length;
         ml := level;
         src := source;
      end Put_Line;

      entry Get
        (msg    : in out Message_Buffers.Message;
         level  : out message_level_type;
         source : out Source_Name_Type)
        when payloadlen > 0
      is
      begin
         msg.Set (To => buffer (1 .. payloadlen));
         level := ml;
         source := src;
         payloadlen := 0;
      end Get;

   end Logger;
   -- codemd: begin segment=logtask caption="Task to generate the log text"
   task body Service_Type is
      msg : Message_Buffers.Message (Physical_Size => 160);  -- arbitrary size
      ml  : message_level_type;
      src : Source_Name_Type;
   begin
      loop
         Logger.Get (msg, ml, src);
         Put_Line
           (rtclsi.Get_Time
            & " "
            & Separator
            & " "
            & Image (ml)
            & " "
            & Separator
            & " ["
            & src
            & "] "
            & Separator
            & msg.Content);
      end loop;
   end Service_Type;
   --codemd: end
   service : Service_Type;
begin
   --Initialize ;
   null;
end toolkit.logs;
