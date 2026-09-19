with System.Storage_Elements; use System.Storage_Elements;
with Ada.Strings.Fixed;       use Ada.Strings.Fixed;
with GNAT.Source_Info;        use GNAT.Source_Info;
with Interfaces;              use Interfaces;
with Interfaces.C;            use Interfaces.C;

with hex;         use hex;
with hal;         use hal;
with hal.i2c;     use hal.i2c;
with stm32.GPIO;
with stm32.i2c;   use stm32.i2c;
with stm32.board; use stm32.board;

with toolkit;        use toolkit;
with toolkit.rtclsi; use toolkit.rtclsi;
with toolkit.led;
with toolkit.led.health;
pragma Elaborate (toolkit.led.health);

with toolkit.logs; use toolkit.logs;
pragma Elaborate (toolkit.logs);

with toolkit.i2c; use toolkit.i2c;
pragma Elaborate (toolkit.i2c);

with toolkit.messages; use toolkit.messages;
with toolkit.datalogs; use toolkit.datalogs;
pragma Elaborate (toolkit.datalogs);

with STTS22H; use STTS22H;
pragma Elaborate (stts22h);

with HT16K33_Alpha; use HT16K33_Alpha;
pragma Elaborate (HT16K33_Alpha);

with getset;

procedure I2cnet is
   myname : toolkit.logs.Source_Name_Type := "......";
   t      : stts22h.Temperature_Type;
   tf     : toolkit.fahrenheit_type;

   s         : hal.i2c.i2c_status;
   low, high : Unsigned_8;
   who, ctrl : Unsigned_8;

   buffer : aliased System.Storage_Elements.Storage_Array (1 .. 128);
   --Status : Int;

   yy, mm, dd, wd : UInt8;
   hh, min, ss    : UInt8;

   binmsg : toolkit.messages.BufferPtr := new toolkit.messages.Buffer;

   procedure stts22h_proc is
      Status : Int;
   begin
      --codemd: begin segment=tempreadapp caption="Application usage of temperature"
      t := stts22h.Read (s);
      tf := toolkit.Convert (centigrade_type (t));
      toolkit.logs.logger.Put_Line
        ("STTS22H Status "
         & s'Image
         & " value "
         & t'Image
         & " or in deg F "
         & tf'image,
         source => myname);
      --codemd: end
      toolkit.rtclsi.Get_Date (yy, mm, dd, wd);
      toolkit.rtclsi.Get_Time (hh, min, ss);
      Status :=
        getset.SetTemperature
          (buffer (buffer'first)'Address,
           Int (buffer'length),
           Int (yy),
           Int (mm),
           Int (dd),
           Int (hh),
           Int (min),
           Int (ss),
           double (tf));
      if Status <= 0 then
         toolkit.logs.logger.Put_Line
           ("Error packing Temperature", source => myname);
      else
         toolkit.logs.logger.Put_Line
           ("Temperature packed " & Status'Image, source => myname);
         binmsg.Clear;
         toolkit.messages.Set
           (binmsg.all,
            buffer (buffer'first)'Address,
            Integer (Status),
            16#11#);
         toolkit.datalogs.Logger.Send (binmsg);
      end if;

   end stts22h_proc;

   d        : Integer := 1;
   disptext : String := "1234567890ABCDEFGHIJKLMNOPQRSTUVWXYZ<>";

   procedure ht16K33_proc is
      Status : HAL.I2C.I2C_Status;
   begin
      Move
        (Source => Enclosing_Entity,
         Target => myname,
         drop   => Ada.Strings.Right,
         pad    => ' ');
      pragma Debug (stm32.GPIO.Toggle (stm32.board.Red_LED));

      ht16k33_alpha.Put_Line
        (Status, disptext (Integer (d) .. Integer (d + 3)));
      toolkit.logs.logger.Put_Line
        ("Put_Line Status " & Status'Image, source => myname);
      d := d + 1;
      if Integer (d) + 3 > disptext'Last then
         d := 1;
      end if;

   end ht16K33_proc;
begin
   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   stts22h.Setup (s);
   toolkit.logs.logger.Put_Line
     ("STTS22H Setup Status " & s'Image, source => myname);
   who := stts22h.WhoRU (s);
   toolkit.logs.logger.Put_Line
     ("STTS22H Status " & s'Image & " Who " & hex.Image (who),
      source => myname);
   ctrl := stts22h.Ctrl (s);
   toolkit.logs.logger.Put_Line
     ("STTS22H Ctrl " & s'Image & " Ctrl " & hex.Image (ctrl),
      source => myname);
   toolkit.i2c.Attach;
   loop
      stm32.GPIO.Toggle (stm32.board.Orange_LED);
      stts22h_proc;
      ht16K33_proc;
      delay 1.0;
   end loop;
end I2cnet;
