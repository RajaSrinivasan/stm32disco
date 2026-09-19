with System.Storage_Elements; use System.Storage_Elements;
with Ada.Strings.Fixed;       use Ada.Strings.Fixed;
with GNAT.Source_Info;        use GNAT.Source_Info;
with Interfaces;              use Interfaces;
with Interfaces.C;            use Interfaces.C;

with hex;          use hex;
with hal;          use hal;
with hal.i2c;      use hal.i2c;
with stm32.GPIO;
with stm32.i2c;    use stm32.i2c;
with stm32.board;  use stm32.board;
with stm32.device; use stm32.device;
with toolkit;      use toolkit;
with toolkit.i2c;  use toolkit.i2c;

with toolkit.rtclsi; use toolkit.rtclsi;
with toolkit.led;
with toolkit.led.health;
pragma Elaborate (toolkit.led.health);

with toolkit.logs; use toolkit.logs;
pragma Elaborate (toolkit.logs);

with toolkit.messages; use toolkit.messages;
with toolkit.datalogs; use toolkit.datalogs;
pragma Elaborate (toolkit.datalogs);

with getset;

with HT16K33_Alpha; use HT16K33_Alpha;

procedure disp is
   myname : toolkit.logs.Source_Name_Type := "......";

   d        : Integer := 1;
   disptext : String := "1234567890ABCDEFGHIJKLMNOPQRSTUVWXYZ<>";
   Status   : HAL.I2C.I2C_Status;

   procedure ht16K33 is
   begin
      Move
        (Source => Enclosing_Entity,
         Target => myname,
         drop   => Ada.Strings.Right,
         pad    => ' ');
      pragma Debug (stm32.GPIO.Toggle (stm32.board.Red_LED));
      loop
         stm32.GPIO.Toggle (stm32.board.Orange_LED);
         ht16k33_alpha.Put_Line
           (Status, disptext (Integer (d) .. Integer (d + 3)));
         toolkit.logs.logger.Put_Line
           ("Put_Line Status " & Status'Image, source => myname);
         d := d + 1;
         if Integer (d) + 3 > disptext'Last then
            d := 1;
         end if;
         delay 1.0;
      end loop;
   end ht16K33;
begin

   Move
     (Source => Enclosing_Entity,
      Target => myname,
      drop   => Ada.Strings.Right,
      pad    => ' ');

   toolkit.i2c.Attach;
   ht16K33;
end disp;
