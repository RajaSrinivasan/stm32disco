with Ada.Text_IO;
with Sim;

package body HW is

   Counter : Unsigned_32 := 0;

   procedure Initialize is null;

   procedure Put (Text : String) is
   begin
      Ada.Text_IO.Put (Text);
   end Put;

   procedure Put_Line (Text : String) is
   begin
      Ada.Text_IO.Put_Line (Text);
   end Put_Line;

   procedure Leds_Off is null;
   procedure Blue (On : Boolean) is null;
   procedure Orange (On : Boolean) is null;

   procedure Red (On : Boolean) is
   begin
      --  The bootloader only turns red on to halt
      if On then
         Sim.Finish ("HALT", 2);
      end if;
   end Red;

   procedure Wait_Ms (Ms : Unsigned_32) is
   begin
      Counter := Counter + Ms * 168_000;
   end Wait_Ms;

   function Cycles return Unsigned_32 is
   begin
      Counter := Counter + 1_000;
      return Counter;
   end Cycles;

end HW;
