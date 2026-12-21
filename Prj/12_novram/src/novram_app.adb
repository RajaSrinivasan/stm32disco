------------------------------------------------------------------------------
--  12_novram: persist setpoints and tuning parameters across reset.
--
--  RAM shadows hold the live values. Flash sectors 10-11 at the top of the
--  STM32F407VG store a CRC-protected snapshot. CLI on USART1 (PB6/PB7);
--  text log on USART2 (PA2/PA3). Green LED is the toolkit health blinker.
------------------------------------------------------------------------------

with Interfaces;

with toolkit.led.health;
pragma Elaborate (toolkit.led.health);
with toolkit.logs;
with toolkit;

with Console;
with Cmd;
with Demo_Vars;
pragma Elaborate (Demo_Vars);
with Flash_IF;
with Hex;
with Novram;

procedure Novram_App is
   myname : constant toolkit.logs.Source_Name_Type := "main  ";

   procedure Log_Slot (Slot : Novram.Slot_Id) is
   begin
      toolkit.logs.logger.Put_Line
        (Novram.Key_Of (Slot) & " " & Novram.Status_Of (Slot)'Image
         & " crc=" & Hex.Image (Novram.CRC_Of (Slot)),
         source => myname);
   end Log_Slot;

begin
   Novram.Initialize;

   toolkit.logs.logger.Put_Line
     ("12_novram " & toolkit.version_string & toolkit.bd & " " & toolkit.bt,
      source => myname);
   toolkit.logs.logger.Put_Line
     ("NOVRAM 0x" & Hex.Image (Flash_IF.Novram_Start)
      & " length 0x" & Hex.Image (Flash_IF.Novram_Length)
      & " first_boot=" & Novram.First_Boot'Image,
      source => myname);

   --  Touch each variable so boot restore / defaulting is visible.
   declare
      Oven   : constant Float := Demo_Vars.Oven_Setpoint.Value;
      Kp     : constant Float := Demo_Vars.Pid_Kp.Value;
      Ki     : constant Float := Demo_Vars.Pid_Ki.Value;
      Period : constant Interfaces.Unsigned_32 :=
        Demo_Vars.Sample_Period_Ms.Value;
      Heat   : constant Boolean := Demo_Vars.Heater_Enable.Value;
      pragma Unreferenced (Oven, Kp, Ki, Period, Heat);
   begin
      for I in 1 .. Novram.Registered_Count loop
         Log_Slot (Novram.Slot_Id (I));
      end loop;
   end;

   Console.Initialize;
   Console.Put_Line ("12_novram ready. type help");
   loop
      declare
         Req : constant String := Console.Receive;
      begin
         Cmd.Execute (Req);
      end;
   end loop;
end Novram_App;
