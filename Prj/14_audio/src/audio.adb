------------------------------------------------------------------------------
--  14_audio: Tonelib (audio-library submodule) on the on-board CS43L22.
--
--  Plug headphones into the 3.5 mm jack (CN5). The demo loops forever:
--    1. C major scale C4 .. C5 on the flute (blue LED toggles per note)
--    2. "Ode to Joy" (flute melody left, violin right, sine bass center)
--    3. pan sweep, square wave, hard left to hard right
--  then logs DMA statistics and starts again.
--
--  Text log: toolkit.logs on USART2 (PA2/PA3, 115200 8N1).
--  LEDs: green 1 Hz = toolkit health blinker (program alive).
--        blue (PD15) toggles on each scale note.
--  Audio: Tonelib_STM32F4 (I2S3 + DMA1 Stream 5 + CS43L22).
------------------------------------------------------------------------------

with Ada.Real_Time; use Ada.Real_Time;

with STM32.Board;
with STM32.GPIO;

with toolkit.led;
with toolkit.led.health;
pragma Elaborate (toolkit.led.health);
with toolkit.logs;

with Tonelib.Notes;       use Tonelib.Notes;
with Tonelib.Instruments; use Tonelib.Instruments;
with Tonelib.Songs;
with Tonelib_STM32F4;

procedure Audio is
   use type Tonelib_STM32F4.Output_Kind;
   myname : constant toolkit.logs.Source_Name_Type := "audio ";

   procedure Log (S : String) is
   begin
      toolkit.logs.logger.Put_Line (S, source => myname);
   end Log;

   procedure Wait_Until_Quiet is
   begin
      while Tonelib_STM32F4.Busy loop
         delay until Clock + Milliseconds (50);
      end loop;
   end Wait_Until_Quiet;

   Scale : constant array (1 .. 8) of MIDI_Note :=
     [To_MIDI (C, 4), To_MIDI (D, 4), To_MIDI (E, 4), To_MIDI (F, 4),
      To_MIDI (G, 4), To_MIDI (A, 4), To_MIDI (B, 4), To_MIDI (C, 5)];

   Pass : Natural := 0;
begin
   toolkit.led.Initialize (STM32.Board.Blue_LED);
   Log ("14_audio " & toolkit.version_string & toolkit.bd & " "
        & toolkit.bt & ": tonelib on CS43L22 headphone jack, "
        & (if Tonelib_STM32F4.Output = Tonelib_STM32F4.Stereo
           then "stereo" else "mono downmix")
        & Tonelib_STM32F4.Frames_Per_Half'Image & " frames per DMA half");

   Tonelib_STM32F4.Start (Initial_Volume => 60);
   Log ("codec up, CS43L22 ID register"
        & Tonelib_STM32F4.Codec_ID'Image & " (expect 224 .. 231)");

   loop
      Pass := Pass + 1;
      Log ("pass" & Pass'Image & ": scale");
      for N of Scale loop
         STM32.GPIO.Toggle (STM32.Board.Blue_LED);
         Tonelib_STM32F4.Play_Note (N, Flute);
         delay until Clock + Milliseconds (300);
         Tonelib_STM32F4.Release_All;
         delay until Clock + Milliseconds (60);
      end loop;
      STM32.GPIO.Clear (STM32.Board.Blue_LED);
      Wait_Until_Quiet;

      Log ("pass" & Pass'Image & ": Ode to Joy");
      Tonelib_STM32F4.Play_Song (Tonelib.Songs.Ode_To_Joy);
      Wait_Until_Quiet;
      delay until Clock + Milliseconds (500);

      Log ("pass" & Pass'Image & ": pan sweep left to right");
      Tonelib_STM32F4.Play_Song (Tonelib.Songs.Pan_Sweep);
      Wait_Until_Quiet;

      Log ("DMA halves filled" & Tonelib_STM32F4.Blocks_Filled'Image
           & ", late" & Tonelib_STM32F4.Late_Fills'Image);
      delay until Clock + Seconds (2);
   end loop;
end Audio;
