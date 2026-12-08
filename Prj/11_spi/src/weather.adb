with System.Storage_Elements ; use System.Storage_Elements ;
with Interfaces ; use Interfaces ;
with Interfaces.C ; use Interfaces.C ;
with Ada.Strings.Fixed ; use Ada.Strings.Fixed ;
with gnat.Source_Info ; use gnat.Source_Info ;

with toolkit.led;
with toolkit.led.health;
pragma Elaborate (toolkit.led.health);

with toolkit.logs ; use toolkit.logs ;
with Toolkit.Packets;
with toolkit.rtclsi; use toolkit.rtclsi;

with toolkit.messages; use toolkit.messages;
with toolkit.datalogs; use toolkit.datalogs;
pragma Elaborate (toolkit.datalogs);

with getset ;
with services ;

with getset;
procedure Weather is

   myname : toolkit.logs.Source_Name_Type := "......";

   buffer : aliased System.Storage_Elements.Storage_Array (1 .. 128);
   binmsg : toolkit.messages.BufferPtr := new toolkit.messages.Buffer;

   Status : Int;

begin
   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   toolkit.datalogs.SetProcessor( services.processor'access );
   toolkit.logs.logger.Put_Line
        ("Weather Station started " , source => myname);

end Weather;
