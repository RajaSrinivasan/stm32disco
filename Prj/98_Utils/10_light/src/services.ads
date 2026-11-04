with Ada.Sequential_IO ;
with System.Storage_Elements ; use System.Storage_Elements ;
with pkts ;
package services 
   with SPARK_Mode => On
is

   package Byte_IO is new Ada.Sequential_IO (System.Storage_Elements.Storage_Element);

   procedure Set_Device( devspec : String ) ;

   -- codemd: segment=inpktsup caption="Singled input port on the supervisor"
   protected InPacket is
      Entry Get( inp : in out pkts.Packet );
      procedure Init ;
      procedure Gotc( c : Storage_Element );
   private
      inpkt : pkts.Packet ;
      message_received : boolean := false ;
   end InPacket ;
   -- codemd: end

   -- codemd: begin segment=supsend caption="SignletonOutgoing port"
   protected OutPacket is
      Entry Send( outp : in out pkts.Packet );
      procedure Init  ;
   private
      outpkt : pkts.Packet ;
      send_in_progress : boolean := false ;
   end OutPacket ;
   -- codemd: end

   -- codemd: begin segment=suprecv caption="Data reception on supervisory"
   -- The design calls for this task being the driver for packet reception
   -- handling each character. It does not have any knowledge of the packet
   -- structure and simply utilizes the InPacket to handle the packetizing
   task Receiver is
      Entry StartReceiving ;
   end Receiver ;
   -- codemd: end

end services ;
