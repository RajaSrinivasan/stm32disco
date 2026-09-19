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

procedure watch is
   myname : toolkit.logs.Source_Name_Type := "......";

   procedure ht16K33_proc is
      Status : HAL.I2C.I2C_Status;
      now    : String := toolkit.rtclsi.Get_Time;
   begin
      Move
        (Source => Enclosing_Entity,
         Target => myname,
         drop   => Ada.Strings.Right,
         pad    => ' ');
      pragma Debug (stm32.GPIO.Toggle (stm32.board.Red_LED));
      now := toolkit.rtclsi.Get_Time;
      ht16k33_alpha.Put_Line (Status, now (4 .. 5) & now (7 .. 8));
      toolkit.logs.logger.Put_Line
        ("Put_Line Status " & Status'Image, source => myname);

   end ht16K33_proc;
begin
   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');
   toolkit.i2c.Attach;
   loop
      stm32.GPIO.Toggle (stm32.board.Orange_LED);
      ht16K33_proc;
      delay 1.0;
   end loop;
end watch;
