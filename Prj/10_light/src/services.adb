with System.Storage_Elements; use System.Storage_Elements;
with ada.Strings.Fixed ; use Ada.Strings.Fixed ;
with gnat.Source_Info ; use gnat.Source_Info ;
with Interfaces ; use Interfaces ;
with Interfaces.C ; use Interfaces.C ;
with hex ;
with toolkit;
with toolkit.rtclsi ; use toolkit.rtclsi ;
with toolkit.logs ;
with toolkit.Packets ; use toolkit.Packets ;
with hal; use hal ;
with getset ;

package body services is

   myname   : toolkit.logs.Source_Name_Type := "......";
   buffer : System.Storage_Elements.Storage_Array(1..toolkit.Packets.MAX_SIZE) ;

   procedure DateTime (mt : Unsigned_8 ; mlen : Int) is
      Status : Int ;
      yy, mm, dd  : int;
      hh, min, ss : int;

   begin
         Status := getset.GetTimestamp( buffer(buffer'First)'address , mlen ,
                                     yy , mm , dd, hh , min , ss ) ;
      if Status < 0
      then
         toolkit.logs.logger.Put_Line
           ("Unpacking Error Message Type : "
            & hex.Image (Unsigned_8 (mt))
            & " Length "
            & hex.Image (Unsigned_8 (mlen)),
            source => myname );
      else
         toolkit.logs.logger.Put_Line
           ("Unpacked Message Type : "
            & hex.Image (Unsigned_8 (mt))
            & " Length "
            & hex.Image (Unsigned_8 (mlen)),
            source => myname );
         toolkit.rtclsi.Set_Date (UInt8(yy-2000) , UInt8(mm) , Uint8(dd) , 0 ) ;
         toolkit.rtclsi.Set_Time (UInt8(hh) , UInt8(min) , UInt8(ss) ) ;
      end if ;
   end DateTime;

   procedure processor( msg : toolkit.messages.BufferPtr ) is
      mt : Storage_Element;
      payloadlen : Storage_Count;
   begin
      if msg.State = toolkit.messages.ChecksumError then
         toolkit.logs.logger.Put_Line
           ("Checksum Error Message Type : "
            & hex.Image (Unsigned_8 (msg.Content (Integer (toolkit.messages.TYPE_IDX))))
            & " Length "
            & hex.Image (Unsigned_8 (msg.Content (Integer (toolkit.messages.LEN_IDX)))),
            source => myname );
         return;
      end if;

      --  LENGTH counts the payload plus the checksum. Decoders see only the
      --  payload bytes, which Retrieve copies without the trailing checksum.
      toolkit.messages.Retrieve (msg.all, buffer, payloadlen, mt);
      if payloadlen = 0 and then mt = 0 then
         toolkit.logs.logger.Put_Line
           ("Unpacking Error - Empty ",
            source => myname );
         return ;
      end if ;
      case mt is
         when toolkit.Packets.Msg_DateTime =>
            DateTime (Unsigned_8 (mt) , Int(payloadlen));
         when others =>
               toolkit.logs.logger.Put_Line
                     ("Unsupported Message Type : "
            & hex.Image (Unsigned_8 (mt))
            & " Length "
            & hex.Image (Unsigned_8 (payloadlen)),
            source => myname );
      end case ;
   end processor ;
begin
   Move
        (Source => Enclosing_Entity,
         Target => myname,
         drop   => Ada.Strings.Right,
         pad    => ' ');
end services ;