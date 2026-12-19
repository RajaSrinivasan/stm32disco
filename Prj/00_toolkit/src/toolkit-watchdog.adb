with Ada.Strings;
with Ada.Strings.Fixed;
with Ada.Task_Identification;
with System;

with STM32.Board;
with STM32.IWDG;

with toolkit.led;
pragma Elaborate (toolkit.led);   --  LEDs (PD12-PD15) initialised
pragma Unreferenced (toolkit.led);
with toolkit.logs;
pragma Elaborate (toolkit.logs);

package body Toolkit.Watchdog is
   pragma SPARK_Mode (Off);

   use Ada.Real_Time;
   package ATI renames Ada.Task_Identification;
   use type ATI.Task_Id;

   subtype Name_Type is toolkit.logs.Source_Name_Type;
   My_Name : constant Name_Type := "wdog  ";

   subtype Slot_Count is Natural range 0 .. Max_Tasks;
   subtype Slot_Index is Slot_Count range 1 .. Max_Tasks;

   type Slot_Type is record
      Used      : Boolean := False;
      Id        : ATI.Task_Id := ATI.Null_Task_Id;
      Name      : Name_Type := (others => ' ');
      Last_Bark : Time := Time_First;  --  last bark, or last bark expected
      Barks     : Natural := 0;
      Misses    : Natural := 0;
   end record;
   type Slot_Array is array (Slot_Index) of Slot_Type;
   type Flag_Array is array (Slot_Index) of Boolean;

   type Bark_Result is (Barked, Enrolled_Result, Rejected_First, Rejected);

   type Check_Report is record
      Missed     : Flag_Array := (others => False);
      Total      : Natural := 0;
      Just_Fired : Boolean := False;
   end record;

   procedure Log
     (Text  : String;
      Level : toolkit.logs.message_level_type := toolkit.logs.INFORMATIONAL)
   is
   begin
      toolkit.logs.logger.Put_Line (Text, level => Level, source => My_Name);
   end Log;

   function Img (N : Natural) return String is
      S : constant String := N'Image;
   begin
      return S (S'First + 1 .. S'Last);
   end Img;

   -- codemd: begin segment=wdregistry caption="Shared watchdog state"
   protected Registry
     with Priority => System.Priority'Last
   is
      procedure Bark
        (Id     : ATI.Task_Id;
         Name   : String;
         Now    : Time;
         Result : out Bark_Result;
         Index  : out Slot_Count);
      procedure Retire (Id : ATI.Task_Id; Index : out Slot_Count);
      procedure Check (Now : Time; Report : out Check_Report);
      procedure Set_Reset (After : Duration);
      function Slot (I : Slot_Index) return Slot_Type;
      function Has_Fired return Boolean;
      function Total return Natural;
      function Count return Slot_Count;
      function Reset_Enabled return Boolean;
      function Reset_After return Duration;
   private
      Slots         : Slot_Array;
      Misses        : Natural := 0;
      Fired_Latch   : Boolean := False;
      Enrolled      : Slot_Count := 0;
      Full_Reported : Boolean := False;
      HW_Reset      : Boolean := False;
      HW_Delay      : Duration := 5.0;
   end Registry;
   -- codemd: end

   protected body Registry is

      procedure Bark
        (Id     : ATI.Task_Id;
         Name   : String;
         Now    : Time;
         Result : out Bark_Result;
         Index  : out Slot_Count) is
      begin
         for I in Slot_Index loop
            if Slots (I).Used and then Slots (I).Id = Id then
               Slots (I).Last_Bark := Now;
               Slots (I).Barks := Slots (I).Barks + 1;
               Result := Barked;
               Index := I;
               return;
            end if;
         end loop;
         --  First bark of this task: enrol it in a free slot
         for I in Slot_Index loop
            if not Slots (I).Used then
               Slots (I) :=
                 (Used      => True,
                  Id        => Id,
                  Name      => (others => ' '),
                  Last_Bark => Now,
                  Barks     => 1,
                  Misses    => 0);
               if Name'Length > 0 then
                  Ada.Strings.Fixed.Move
                    (Source => Name,
                     Target => Slots (I).Name,
                     Drop   => Ada.Strings.Right,
                     Pad    => ' ');
               else
                  Slots (I).Name :=
                    "task" & (if I < 10 then "0" else "") & Img (I);
               end if;
               Enrolled := Enrolled + 1;
               Result := Enrolled_Result;
               Index := I;
               return;
            end if;
         end loop;
         Index := 0;
         if Full_Reported then
            Result := Rejected;
         else
            Full_Reported := True;
            Result := Rejected_First;
         end if;
      end Bark;

      procedure Retire (Id : ATI.Task_Id; Index : out Slot_Count) is
      begin
         Index := 0;
         for I in Slot_Index loop
            if Slots (I).Used and then Slots (I).Id = Id then
               Slots (I).Used := False;
               Enrolled := Enrolled - 1;
               Index := I;
               return;
            end if;
         end loop;
      end Retire;

      -- codemd: begin segment=wdcheck caption="Counting missed barks"
      procedure Check (Now : Time; Report : out Check_Report) is
      begin
         Report := (Missed => (others => False), Total => Misses,
                    Just_Fired => False);
         if Fired_Latch then
            return;
         end if;
         for I in Slot_Index loop
            if Slots (I).Used
              and then Now - Slots (I).Last_Bark > Bark_Period + Grace
            then
               --  One expected bark did not arrive. Move the expectation
               --  on by one period so a silent task costs one miss per
               --  100 ms, not one miss per check.
               Slots (I).Last_Bark := Slots (I).Last_Bark + Bark_Period;
               Slots (I).Misses := Slots (I).Misses + 1;
               Misses := Misses + 1;
               Report.Missed (I) := True;
            end if;
         end loop;
         Report.Total := Misses;
         if Misses >= Miss_Limit then
            Fired_Latch := True;
            Report.Just_Fired := True;
         end if;
      end Check;
      -- codemd: end

      procedure Set_Reset (After : Duration) is
      begin
         HW_Reset := True;
         HW_Delay := After;
      end Set_Reset;

      function Slot (I : Slot_Index) return Slot_Type is (Slots (I));
      function Has_Fired return Boolean is (Fired_Latch);
      function Total return Natural is (Misses);
      function Count return Slot_Count is (Enrolled);
      function Reset_Enabled return Boolean is (HW_Reset);
      function Reset_After return Duration is (HW_Delay);
   end Registry;

   -- codemd: begin segment=taskregister caption="Registration by a task"
   procedure Bark (Name : String := "") is
      Result : Bark_Result;
      Index  : Slot_Count;
   begin
      Registry.Bark (ATI.Current_Task, Name, Clock, Result, Index);
      -- codemd: skipbegin
      case Result is
         when Barked | Rejected =>
            null;
         when Enrolled_Result =>
            declare
               S : constant Slot_Type := Registry.Slot (Index);
            begin
               Log ("enrolled " & S.Name & " slot " & Img (Index)
                    & " (" & Img (Registry.Count) & " watched)");
            end;
         when Rejected_First =>
            Log ("enrolment table full (Max_Tasks =" & Max_Tasks'Image
                 & "); extra tasks are not watched", toolkit.logs.ERROR);
      end case;
      -- codemd: skipend
   end Bark;
   -- codemd: end

   procedure Retire is
      Index : Slot_Count;
   begin
      Registry.Retire (ATI.Current_Task, Index);
      if Index > 0 then
         Log ("retired " & Registry.Slot (Index).Name);
      end if;
   end Retire;

   procedure Enable_Hardware_Reset (After : Duration := 5.0) is
   begin
      Registry.Set_Reset (After);
      Log ("hardware reset on fire enabled, after" & After'Image & " s");
   end Enable_Hardware_Reset;

   function Fired return Boolean is (Registry.Has_Fired);
   function Total_Misses return Natural is (Registry.Total);
   function Enrolled_Count return Natural is (Registry.Count);

   -- codemd: begin segment=wdmonitor caption="The monitor task"
   --  Above every ordinary task so that a busy task cannot starve the
   --  check; below the logger's ceiling (System.Priority'Last).
   task Monitor with Priority => System.Priority'Last - 1;

   task body Monitor is
      Next   : Time := Clock;
      Report : Check_Report;
   begin
      Log ("armed: bark every 100 ms (10 Hz), fires at"
           & Natural'Image (Miss_Limit) & " missed barks in total");
      loop
         Next := Next + Bark_Period;
         delay until Next;
         Registry.Check (Clock, Report);
         for I in Slot_Index loop
            if Report.Missed (I) then
               declare
                  S : constant Slot_Type := Registry.Slot (I);
               begin
                  Log ("missed bark " & S.Name & " misses " & Img (S.Misses)
                       & " total " & Img (Report.Total) & "/"
                       & Img (Miss_Limit), toolkit.logs.WARNING);
               end;
            end if;
         end loop;
         exit when Report.Just_Fired;
      end loop;
      -- codemd: skipbegin
      --  Fired. Latched until reset.
      Log ("WATCHDOG FIRED: " & Img (Report.Total) & " missed barks",
           toolkit.logs.CRITICAL);
      for I in Slot_Index loop
         declare
            S : constant Slot_Type := Registry.Slot (I);
         begin
            if S.Used then
               Log (S.Name & " barks " & Img (S.Barks) & " misses "
                    & Img (S.Misses)
                    & (if S.Misses > 0 then " <- silent" else ""),
                    toolkit.logs.CRITICAL);
            end if;
         end;
      end loop;
      -- codemd: skipend
      declare
         Fired_At    : constant Time := Clock;
         Reset_Armed : Boolean := False;
      begin
         Next := Fired_At;
         loop
            STM32.Board.Toggle (STM32.Board.Orange_LED);
            if Registry.Reset_Enabled and then not Reset_Armed
              and then Clock - Fired_At >= To_Time_Span (Registry.Reset_After)
            then
               Log ("starting IWDG: hardware reset in about 100 ms",
                    toolkit.logs.CRITICAL);
               STM32.IWDG.Initialize_Watchdog (STM32.IWDG.Divider_32, 100);
               STM32.IWDG.Start_Watchdog;
               Reset_Armed := True;
            end if;
            Next := Next + Blink_Half_Period;
            delay until Next;
         end loop;
      end;

   end Monitor;
   -- codemd: end

end Toolkit.Watchdog;
