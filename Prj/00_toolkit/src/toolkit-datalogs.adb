with Interfaces;              use Interfaces;
with System.Storage_Elements; use System.Storage_Elements;
with Ada.Interrupts.Names;    use Ada.Interrupts.Names;
with Ada.Strings.Fixed;       use Ada.Strings.Fixed;
with GNAT.Source_Info;        use GNAT.Source_Info;

with hex; use hex;

with STM32.Device; use STM32.Device;
with stm32.GPIO;   use stm32.GPIO;
with STM32.Board ;
with HAL; use HAL;

with Serial_Io;        use Serial_IO;
with Serial_Io.Binary; use Serial_IO.Binary;

with toolkit.logs;
with toolkit.led ;
package body toolkit.datalogs is
   pragma SPARK_Mode (Off);

   Incoming : aliased Buffer;
   Outgoing : aliased Buffer;

   BinaryPort : serial_io.Peripheral_Descriptor :=
     (Transceiver    => USART_3'Access,
      Transceiver_AF => GPIO_AF_USART3_7,
      Tx_Pin         => PB10,
      Rx_Pin         => PB11);

   DataLogCom :
     serial_io.Binary.Serial_Port
       (Device => BinaryPort.Transceiver,
        IRQ => USART3_Interrupt,
        IRQ_Priority => Interrupt_Priority'Last);
   protected body Logger is
      -- Application interface. Enables different tasks to send datalogs without
      -- interfering with each other. The entry serializes the access to this
      -- object or facility
      entry Send (Msg : not null toolkit.messages.BufferPtr) when not available
      is
      begin
         pragma Debug(stm32.gpio.Toggle ( stm32.Board.Red_LED ) ) ;
         nxtmsg := msg;
         available := true;
      end Send;

      entry Get (msg : out toolkit.messages.BufferPtr) when available is
      begin
         msg := nxtmsg;
         available := false;
         nxtmsg := null;
      end Get;

   end Logger;

   procedure Initialize is
   begin
      Initialize_Hardware (BinaryPort);
      Configure (DataLogCom.Device, Baud_Rate => 115_200);
   end Initialize;
   task body Sender_Service is
      nxtmsg : BufferPtr;
   begin
      --codemd: begin segment=outmsg caption="Message Sender"
      loop
         Logger.Get (nxtmsg);
         toolkit.messages.Set (Outgoing, nxtmsg.all);
         Serial_Io.Binary.Send (DataLogCom, Outgoing'unchecked_access);
         Outgoing.Await_Transmission_Complete;
      end loop;
      --codemd: end
   end Sender_Service;
   myname   : toolkit.logs.Source_Name_Type := "......";
   procedure Processor( msg : toolkit.messages.BufferPtr ) is
      mt : Storage_Element;
      payloadlen : Natural;
   begin
      mt := msg.Content (Integer (toolkit.messages.TYPE_IDX));
      payloadlen := toolkit.messages.Payload_Length (msg.all);
      if msg.State = toolkit.messages.ChecksumError then
         toolkit.logs.logger.Put_Line
              ("Checksum Error Message Type : "
               & hex.Image (Unsigned_8 (mt))
               & " Length "
               & hex.Image (Unsigned_8 (payloadlen)),
               source => myname);
         return;
      end if;
      toolkit.logs.logger.Put_Line
           ("Message Type : "
            & hex.Image (Unsigned_8 (mt))
            & " Length "
            & hex.Image (Unsigned_8 (payloadlen)),
            source => myname);
   end Processor ;
   msgproc : toolkit.messages.Message_Processor := Processor'access ;

   procedure SetProcessor( proc : toolkit.messages.Message_Processor ) is
   begin
      msgproc := proc ;
   end SetProcessor; 
   task body Receiver_Service is
   begin
      Move
        (Source => Enclosing_Entity,
         Target => myname,
         drop   => Ada.Strings.Right,
         pad    => ' ');
      --codemd: begin segment=inmsg caption="Message Receivers"
      loop
         Incoming.Clear;
         Serial_Io.Binary.Receive (DataLogCom, Incoming'access);
         Incoming.Await_Reception_Complete;
         --  Processors see ChecksumError and must not apply the payload.
         msgproc( Incoming'access );
      end loop;
      --codemd: end
   end Receiver_Service;

   service  : Sender_Service;
   receiver : Receiver_Service;

begin
   Initialize;
end toolkit.datalogs;
