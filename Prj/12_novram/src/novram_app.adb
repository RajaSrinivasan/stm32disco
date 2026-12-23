------------------------------------------------------------------------------
--  12_novram: persist setpoints and tuning parameters across reset.
--
--  RAM shadows hold the live values. Flash sectors 10-11 at the top of the
--  STM32F407VG store a CRC-protected snapshot. Console output and USART1
--  setup use toolkit.cli (PB6/PB7). The nv commands live in
--  toolkit.novram.cli and are attached with Register. The receive loop
--  stays here so the prompt remains nv>; toolkit.cli.Receive is not
--  public. Text log on USART2 (PA2/PA3). Green LED is the toolkit health
--  blinker.
------------------------------------------------------------------------------

with Interfaces;

with toolkit.led.health;
pragma Elaborate (toolkit.led.health);
with toolkit.logs;
with toolkit;
with toolkit.cli;
with toolkit.cli.cmd;

with Serial_IO.Nonblocking;
with Message_Buffers;

with Demo_Vars;
pragma Elaborate (Demo_Vars);
with toolkit.novram;
with toolkit.novram.cli;
with Hex;

procedure Novram_App is
   myname : constant toolkit.logs.Source_Name_Type := "main  ";

   Incoming : aliased Message_Buffers.Message (Physical_Size => 80);

   procedure Log_Slot (Slot : toolkit.novram.Slot_Id) is
   begin
      toolkit.logs.logger.Put_Line
        (toolkit.novram.Key_Of (Slot) & " " & toolkit.novram.Status_Of (Slot)'Image
         & " crc=" & Hex.Image (toolkit.novram.CRC_Of (Slot)),
         source => myname);
   end Log_Slot;

   function Receive return String is
   begin
      toolkit.cli.Put ("nv> ");
      Serial_IO.Nonblocking.Receive
        (toolkit.cli.COM_cli, Incoming'Unchecked_Access);
      Incoming.Await_Reception_Complete;
      return Incoming.Content;
   end Receive;

   function First_Token (Req : String) return String is
      Start : Integer := Req'First;
      Stop  : Integer;
   begin
      if Req'Length = 0 then
         return "";
      end if;
      while Start <= Req'Last and then Req (Start) = ' ' loop
         Start := Start + 1;
      end loop;
      if Start > Req'Last then
         return "";
      end if;
      Stop := Start;
      while Stop < Req'Last and then Req (Stop + 1) /= ' ' loop
         Stop := Stop + 1;
      end loop;
      return Req (Start .. Stop);
   end First_Token;

begin
   toolkit.novram.Initialize ("disco");
   toolkit.novram.Set_Text_Codec
     (Slot  => Demo_Vars.Pid.Id,
      Image => Demo_Vars.Pid_Image'Access,
      Parse => null);

   toolkit.logs.logger.Put_Line
     ("12_novram " & toolkit.version_string & toolkit.bd & " " & toolkit.bt,
      source => myname);
   declare
      Db : constant toolkit.novram.Database_Info := toolkit.novram.Info;
   begin
      toolkit.logs.logger.Put_Line
        ("db " & Db.Name (1 .. Db.Name_Length)
         & " v" & Db.Version'Image
         & " slots" & Db.Slots_Occupied'Image & "/"
         & Db.Slots_Available'Image
         & " contents " & Hex.Image (Db.Contents_CRC)
         & " first_boot=" & Db.First_Boot'Image
         & " mismatch=" & Db.Mismatch'Image,
         source => myname);
      if Db.Mismatch then
         toolkit.logs.logger.Put_Line
           ("NOVRAM mismatch: stored version"
            & Db.Stored_Version'Image
            & " name "
            & Db.Stored_Name (1 .. Db.Stored_Name_Length)
            & " flags"
            & Db.Stored_Flags'Image
            & "; firmware expects version"
            & Db.Version'Image
            & " name "
            & Db.Name (1 .. Db.Name_Length)
            & ". Banks left intact. nv defaults to wipe.",
            level => toolkit.logs.ERROR, source => myname);
      end if;
   end;
   toolkit.logs.logger.Put_Line
     ("NOVRAM 0x" & Hex.Image (toolkit.novram.Novram_Start)
      & " length 0x" & Hex.Image (toolkit.novram.Novram_Length),
      source => myname);

   if not toolkit.novram.Mismatched then
      --  Touch each variable so boot restore / defaulting is visible.
      declare
         Oven   : constant Float := Demo_Vars.Oven_Setpoint.Value;
         Gains  : constant Demo_Vars.Pid_Gains := Demo_Vars.Pid.Value;
         Period : constant Interfaces.Unsigned_32 :=
           Demo_Vars.Sample_Period.Value;
         Heat   : constant Boolean := Demo_Vars.Heater_Enable.Value;
         pragma Unreferenced (Oven, Gains, Period, Heat);
      begin
         for I in 1 .. toolkit.novram.Registered_Count loop
            Log_Slot (toolkit.novram.Slot_Id (I));
         end loop;
      end;
   end if;

   toolkit.cli.Initialize;
   Incoming.Set_Terminator (To => ASCII.CR);
   if not toolkit.novram.cli.Register then
      toolkit.cli.Put_Line ("could not register nv");
   end if;
   toolkit.cli.Put_Line ("12_novram ready. type help");
   loop
      declare
         Req : constant String := Receive;
      begin
         toolkit.cli.cmd.Execute (Req);
         if First_Token (Req) = "help" then
            toolkit.novram.cli.Put_Help;
         end if;
      end;
   end loop;
end Novram_App;
