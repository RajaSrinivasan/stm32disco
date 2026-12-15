------------------------------------------------------------------------------
--  Tonelib_STM32F4: Tonelib sink for the STM32F4 Discovery on-board audio.
--
--  CS43L22 DAC, headphone jack CN5. Uses Ada_Drivers_Library's
--  STM32.Board.Initialize_Audio (I2S3 master at 48 kHz, PLLI2S, CS43L22
--  reset on PD4 and control over I2C1 PB6/PB9) and streams Tonelib frames
--  with DMA1 Stream 5 channel 0 (SPI3_TX) in circular double-buffer mode.
--  A feeder task refills the half that just finished on each
--  transfer-complete interrupt.
--
--  I2S3 is SPI3 hardware, so SPI3 is not available while this runs.
--
--  Thread safety: the renderer lives in a protected object; Play_* and
--  Busy may be called from any task.
------------------------------------------------------------------------------

with System;
with Tonelib.Types;       use Tonelib.Types;
with Tonelib.Notes;       use Tonelib.Notes;
with Tonelib.Instruments; use Tonelib.Instruments;
with Tonelib.Sequencer;   use Tonelib.Sequencer;
with Interfaces;          use Interfaces;

package Tonelib_STM32F4 is

   --  Compile-time output switch.
   --  Stereo       : Fill_Frames, per-voice pan, 256 frames per half.
   --  Mono_Downmix : Fill_Samples (dry sum, same on L and R), rendered in
   --                 place into a 128-frame half, so half the DMA RAM.
   type Output_Kind is (Stereo, Mono_Downmix);
   Output : constant Output_Kind := Stereo;

   Frames_Per_Half : constant := (if Output = Stereo then 256 else 128);
   --  DMA RAM = 2 halves * Frames_Per_Half * 4 bytes
   --          = 2048 bytes (Stereo) or 1024 bytes (Mono_Downmix).
   --  One half lasts Frames_Per_Half / 48 kHz = 5.33 ms (Stereo).

   subtype Volume is Unsigned_8 range 0 .. 100;

   --  Codec + I2S + DMA bring-up, then audio streams (silence until a
   --  note or song starts). Call once.
   procedure Start (Initial_Volume : Volume := 60);

   procedure Set_Volume (Level : Volume);

   procedure Play_Note
     (Note : MIDI_Note; Instr : Instrument_Id; Vel : Velocity := 100);
   procedure Play_Note
     (Note : MIDI_Note; Instr : Instrument_Id; Vel : Velocity;
      Pan  : Pan_Position);
   procedure Release_All;
   procedure Play_Song (Tune : Song);

   --  True while a song plays or any voice is still sounding (release).
   function Busy return Boolean;

   --  Diagnostics.
   function Blocks_Filled return Unsigned_32;  --  halves refilled
   function Late_Fills return Unsigned_32;     --  refill crossed a swap
   function Codec_ID return Unsigned_8;        --  CS43L22 ID register

   Feeder_Priority : constant System.Priority := System.Priority'Last;

end Tonelib_STM32F4;
