with Interfaces;
with toolkit.novram;
with toolkit.novram.slots;

--  One Slots instance per type. Pid_Gains is a record: one slot, one CRC
--  over the whole value.
package Demo_Vars is
   pragma Elaborate_Body;

   type Pid_Gains is record
      Kp : Float := 1.25;
      Ki : Float := 0.05;
   end record;

   package Float_NV is new toolkit.novram.slots
     (Item => Float, Kind => toolkit.novram.Kind_Float);
   package U32_NV is new toolkit.novram.slots
     (Item => Interfaces.Unsigned_32, Kind => toolkit.novram.Kind_U32);
   package Bool_NV is new toolkit.novram.slots
     (Item => Boolean, Kind => toolkit.novram.Kind_Bool);
   package Pid_NV is new toolkit.novram.slots
     (Item => Pid_Gains, Kind => toolkit.novram.Kind_Record);

   Oven_Setpoint : Float_NV.Variable;
   Pid           : Pid_NV.Variable;
   Sample_Period : U32_NV.Variable;
   Heater_Enable : Bool_NV.Variable;

   function Pid_Image (Slot : toolkit.novram.Slot_Id) return String;
   --  Typed image for nv get pid, matching Pid_Gains'Image.
end Demo_Vars;
