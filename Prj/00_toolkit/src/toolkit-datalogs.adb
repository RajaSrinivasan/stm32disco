
with System.Storage_Elements ; use System.Storage_Elements ;
with Ada.Interrupts.Names ; use Ada.Interrupts.Names ;
with STM32.Device; use STM32.Device;
with HAL; use HAL ;

with Serial_Io; use Serial_IO;
with Serial_Io.Binary ; use Serial_IO.Binary ;
package body toolkit.datalogs is

   Incoming : aliased Buffer ;
   Outgoing : aliased Buffer ;

   BinaryPort : serial_io.Peripheral_Descriptor := 
      (Transceiver    => USART_3'Access,
       Transceiver_AF => GPIO_AF_USART3_7,
       Tx_Pin         => PB10 ,
       Rx_Pin         => PB11 ); 

   DataLogCom : serial_io.Binary.Serial_Port ( Device => BinaryPort.Transceiver,
        IRQ => USART3_Interrupt,
        IRQ_Priority => Interrupt_Priority'Last);
   protected body Logger
      with Priority => System.Priority'Last
   is
      -- Application interface. Enables different tasks to send datalogs without
      -- interfering with each other. The entry serializes the access to this
      -- object or facility
      procedure Send(Msg : not null access Buffer) 
      is
      begin
         Serial_Io.Binary.Send(DataLogCom , Msg) ;
      end Send ;

   end Logger;

   procedure Initialize is
   begin
      Initialize_Hardware( BinaryPort );
      Configure (DataLogCom.Device, Baud_Rate => 115_200);
   end Initialize ;

begin
   Initialize ;
end toolkit.datalogs;