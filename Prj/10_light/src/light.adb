with hal.i2c;
with System.Storage_Elements ; use System.Storage_Elements ;
with Interfaces ; use Interfaces ;
with Interfaces.C ; use Interfaces.C ;
with Ada.Strings.Fixed ; use Ada.Strings.Fixed ;
with gnat.Source_Info ; use gnat.Source_Info ;
with toolkit.led;
with toolkit.led.health;
pragma Elaborate (toolkit.led.health);

with toolkit.i2c;
with toolkit.logs ; use toolkit.logs ;
with Toolkit.Packets;
with toolkit.rtclsi; use toolkit.rtclsi;

with toolkit.messages; use toolkit.messages;
with toolkit.datalogs; use toolkit.datalogs;
pragma Elaborate (toolkit.datalogs);

with hal ; use hal ;
with hal.i2c ;

with tsl2591x ;

with getset ;
with services ;
procedure Light is

   myname : toolkit.logs.Source_Name_Type := "......";

   buffer : aliased System.Storage_Elements.Storage_Array (1 .. 128);
   binmsg : toolkit.messages.BufferPtr := new toolkit.messages.Buffer;

   Status : Int;
   who : Unsigned_8 := 0 ;
   ls : tsl2591x.TSL2591X_LightSensor ;

   i2cstatus : hal.i2c.I2C_Status ;
   ch0 , ch1 : Unsigned_16 ;
   lux,irratio : float ;


   yy, mm, dd, wd : UInt8;
   hh, min, ss    : UInt8;

   procedure Diagnostics is
      ctrl, en, curstat  : hal.i2c.i2c_data (1 .. 1);
   begin
      toolkit.i2c.Read (i2cstatus , tsl2591x.Addr , tsl2591x.REG_CONTROL , ctrl );
      toolkit.logs.logger.Put_Line
         ("TSL2591 Ctrl Status "
         & i2cstatus'Image
         & " value "
         & ctrl(1)'Image ,
         source => myname);

      toolkit.i2c.Read ( i2cstatus , tsl2591x.Addr , tsl2591x.REG_ENABLE , en );  
      toolkit.logs.logger.Put_Line
         ("TSL2591 Enable Status "
         & i2cstatus'Image
         & " value "
         & en(1)'Image ,
         source => myname);

      toolkit.i2c.Read ( i2cstatus , tsl2591x.Addr , tsl2591x.REG_STATUS , en );  
      toolkit.logs.logger.Put_Line
         ("TSL2591 Current Sensor Status "
         & i2cstatus'Image
         & " value "
         & curstat(1)'Image ,
         source => myname);
   end Diagnostics;

begin
   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   toolkit.datalogs.SetProcessor( services.processor'access );
   tsl2591x.Initialize (This => ls , 
                        Status => i2cstatus ) ;
   toolkit.logs.logger.Put_Line
        ("TSL2591 Init Status "
         & i2cstatus'Image );
   delay 1.0 ;
   who := tsl2591x.WhoRU (ls , i2cstatus ) ;
   toolkit.logs.logger.Put_Line
      ("TSL2591 WhoRU Status "
         & i2cstatus'Image
         & " value "
         & who'Image ,
         source => myname);
   Diagnostics ;
   loop
      tsl2591x.Read (ls , i2cstatus , ch0 , ch1 ) ;
      tsl2591x.Calculate_Lux(ls , ch0 , ch1 , lux , irratio );
      toolkit.logs.logger.Put_Line
         ("TSL2591 Read Status "
            & i2cstatus'Image
            & " value Ch0="
            & ch0'Image & " Ch1="
            & ch1'Image & " Lux=" 
            & lux'Image & " IR ratio="
            & irratio'image ,
            source => myname);

      toolkit.rtclsi.Get_Date (yy, mm, dd, wd);
      toolkit.rtclsi.Get_Time (hh, min, ss);

      Status := getset.SetLight( buffer (buffer'first)'Address, Int (buffer'length),
                     Unsigned_32(ch0) , Unsigned_32(ch1) , Interfaces.C.double(lux) , Interfaces.C.double(irratio) );
      if Status <= 0 then
         toolkit.logs.logger.Put_Line
           ("Error packing Light values " , source => myname);
      else
         toolkit.logs.logger.Put_Line
           ("Light packed " & Status'Image, source => myname);
         binmsg.Clear;
         toolkit.messages.Set
              (binmsg.all,
               buffer (buffer'first)'Address,
               Integer (Status),
               Toolkit.Packets.msg_Light );
         toolkit.datalogs.Logger.Send (binmsg);
      end if ;
      delay 1.0 ;
   end loop ;
end Light;
