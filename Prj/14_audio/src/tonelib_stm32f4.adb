with Ada.Interrupts.Names;
with CS43L22;
with STM32.Board;          use STM32.Board;
with STM32.Device;         use STM32.Device;
with STM32.DMA;            use STM32.DMA;
with Tonelib.Render;

package body Tonelib_STM32F4 is

   use type System.Address;

   --  Two DMA halves, interleaved L/R 16-bit (I2S Philips slot order).
   subtype Half_Index is Natural range 0 .. Frames_Per_Half - 1;
   --  Filled by Start before the DMA runs, so no initial value (keeps the
   --  2 KB out of .data, i.e. out of Flash).
   Half_0, Half_1 : Frame_Array (Half_Index);

   Half_Words : constant := Frames_Per_Half * 2;  --  DMA count, halfwords

   Audio_DMA        : DMA_Controller renames DMA_1;
   Audio_DMA_Chan   : constant DMA_Channel_Selector := Channel_0;
   Audio_DMA_Stream : constant DMA_Stream_Selector := Stream_5;

   Filled, Late : Unsigned_32 := 0 with Volatile;
   Started      : Boolean := False;
   ID           : Unsigned_8 := 0;

   ------------
   -- Engine --
   ------------

   protected Engine with Priority => Feeder_Priority is
      procedure Fill (Buf : System.Address);
      procedure Note
        (N : MIDI_Note; I : Instrument_Id; V : Velocity; P : Pan_Position);
      procedure Note (N : MIDI_Note; I : Instrument_Id; V : Velocity);
      procedure Release;
      procedure Song_Start (Tune : Song);
      function Is_Busy return Boolean;
   private
      R : Tonelib.Render.Renderer;
   end Engine;

   protected body Engine is

      procedure Fill (Buf : System.Address) is
      begin
         case Output is
            when Stereo =>
               declare
                  Frames : Frame_Array (Half_Index) with
                    Import, Address => Buf;
               begin
                  Tonelib.Render.Fill_Frames (R, Frames);
               end;
            when Mono_Downmix =>
               --  Render N mono samples into the first half of the
               --  buffer, then spread them to L/R from the end down
               --  (slot 2k and 2k+1 never overwrite an unread sample k).
               declare
                  Slots : Sample_Array (0 .. 2 * Frames_Per_Half - 1) with
                    Import, Address => Buf;
                  Mono  : Sample_Array (Half_Index) with
                    Import, Address => Buf;
               begin
                  Tonelib.Render.Fill_Samples (R, Mono);
                  for K in reverse Half_Index loop
                     Slots (2 * K + 1) := Slots (K);
                     Slots (2 * K)     := Slots (K);
                  end loop;
               end;
         end case;
      end Fill;

      procedure Note
        (N : MIDI_Note; I : Instrument_Id; V : Velocity; P : Pan_Position) is
      begin
         Tonelib.Render.Play_Note (R, N, I, V, P);
      end Note;

      procedure Note (N : MIDI_Note; I : Instrument_Id; V : Velocity) is
      begin
         Tonelib.Render.Play_Note (R, N, I, V);
      end Note;

      procedure Release is
      begin
         Tonelib.Render.Release_All (R);
      end Release;

      procedure Song_Start (Tune : Song) is
      begin
         Tonelib.Render.Play_Song (R, Tune);
      end Song_Start;

      function Is_Busy return Boolean is (Tonelib.Render.Busy (R));

   end Engine;

   ------------------
   -- DMA_Transfer --
   ------------------

   protected DMA_Transfer with
     Interrupt_Priority => System.Interrupt_Priority'Last
   is
      procedure Start;
      entry Wait_Complete (Free : out System.Address);
      function In_Flight return System.Address;
   private
      procedure Handler with
        Attach_Handler => Ada.Interrupts.Names.DMA1_Stream5_Interrupt;
      Completed : Boolean := False;
   end DMA_Transfer;

   protected body DMA_Transfer is

      procedure Start is
         Config : DMA_Stream_Configuration;
      begin
         Enable_Clock (Audio_DMA);
         Config.Channel                      := Audio_DMA_Chan;
         Config.Direction                    := Memory_To_Peripheral;
         Config.Increment_Peripheral_Address := False;
         Config.Increment_Memory_Address     := True;
         Config.Peripheral_Data_Format       := HalfWords;
         Config.Memory_Data_Format           := HalfWords;
         Config.Operation_Mode               := Circular_Mode;
         Config.Priority                     := Priority_High;
         Config.FIFO_Enabled                 := False;
         Config.FIFO_Threshold               :=
           FIFO_Threshold_Full_Configuration;
         Config.Memory_Burst_Size            := Memory_Burst_Single;
         Config.Peripheral_Burst_Size        := Peripheral_Burst_Single;
         Configure (Audio_DMA, Audio_DMA_Stream, Config);

         Configure_Data_Flow
           (Audio_DMA, Audio_DMA_Stream,
            Source      => Half_0'Address,
            Destination => Audio_I2S.Data_Register_Address,
            Data_Count  => Half_Words);

         Enable_Interrupt
           (Audio_DMA, Audio_DMA_Stream, Transfer_Complete_Interrupt);

         Configure_Double_Buffered_Mode
           (This              => Audio_DMA,
            Stream            => Audio_DMA_Stream,
            Buffer_0_Value    => Half_0'Address,
            Buffer_1_Value    => Half_1'Address,
            First_Buffer_Used => Memory_Buffer_0);
         Enable_Double_Buffered_Mode (Audio_DMA, Audio_DMA_Stream);
         Clear_All_Status (Audio_DMA, Audio_DMA_Stream);
         Enable (Audio_DMA, Audio_DMA_Stream);
      end Start;

      entry Wait_Complete (Free : out System.Address) when Completed is
      begin
         Completed := False;
         --  The half not being read by DMA is the one that just finished.
         Free := (if In_Flight = Half_0'Address then Half_1'Address
                  else Half_0'Address);
      end Wait_Complete;

      function In_Flight return System.Address is
        (case Current_Memory_Buffer (Audio_DMA, Audio_DMA_Stream) is
            when Memory_Buffer_0 => Half_0'Address,
            when Memory_Buffer_1 => Half_1'Address);

      procedure Handler is
      begin
         for Flag in DMA_Status_Flag loop
            if Status (Audio_DMA, Audio_DMA_Stream, Flag) then
               if Flag = Transfer_Complete_Indicated then
                  Completed := True;
               end if;
               Clear_Status (Audio_DMA, Audio_DMA_Stream, Flag);
            end if;
         end loop;
      end Handler;

   end DMA_Transfer;

   ------------
   -- Feeder --
   ------------

   task Feeder with Priority => Feeder_Priority;

   task body Feeder is
      Free : System.Address;
   begin
      --  Blocks here until Start has enabled the DMA and the first half
      --  has played.
      loop
         DMA_Transfer.Wait_Complete (Free);
         Engine.Fill (Free);
         --  If the DMA is now reading the half we just wrote, the refill
         --  overran the 5.3 ms deadline (an audible glitch).
         if DMA_Transfer.In_Flight = Free then
            Late := Late + 1;
         end if;
         Filled := Filled + 1;
      end loop;
   end Feeder;

   -----------
   -- Start --
   -----------

   procedure Start (Initial_Volume : Volume := 60) is
   begin
      if Started then
         return;
      end if;
      Started := True;
      --  ADL: I2S3 pins PC7 (MCK) PC10 (SCK) PC12 (SD) PA4 (WS), AF6;
      --  PLLI2S; I2S3 master TX 48 kHz 16-bit Philips with TX DMA request;
      --  CS43L22 reset PD4 low/high; I2C1 PB6/PB9 100 kHz; codec init
      --  (headphone, volume 0).
      Initialize_Audio;
      ID := Unsigned_8 (Audio_DAC.Read_ID);
      Engine.Fill (Half_0'Address);
      Engine.Fill (Half_1'Address);
      DMA_Transfer.Start;
      Audio_DAC.Set_Volume (CS43L22.Volume_Level (Initial_Volume));
      Audio_DAC.Play;
   end Start;

   procedure Set_Volume (Level : Volume) is
   begin
      Audio_DAC.Set_Volume (CS43L22.Volume_Level (Level));
   end Set_Volume;

   procedure Play_Note
     (Note : MIDI_Note; Instr : Instrument_Id; Vel : Velocity := 100) is
   begin
      Engine.Note (Note, Instr, Vel);
   end Play_Note;

   procedure Play_Note
     (Note : MIDI_Note; Instr : Instrument_Id; Vel : Velocity;
      Pan  : Pan_Position) is
   begin
      Engine.Note (Note, Instr, Vel, Pan);
   end Play_Note;

   procedure Release_All is
   begin
      Engine.Release;
   end Release_All;

   procedure Play_Song (Tune : Song) is
   begin
      Engine.Song_Start (Tune);
   end Play_Song;

   function Busy return Boolean is (Engine.Is_Busy);

   function Blocks_Filled return Unsigned_32 is (Filled);
   function Late_Fills return Unsigned_32 is (Late);
   function Codec_ID return Unsigned_8 is (ID);

end Tonelib_STM32F4;
