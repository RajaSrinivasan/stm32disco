with Interfaces;
with Novram.Slots;

--  One Slots instance per type. Pid_Gains is a record: one slot, one CRC
--  over the whole value.
package Demo_Vars is
   pragma Elaborate_Body;

   type Pid_Gains is record
      Kp : Float := 1.25;
      Ki : Float := 0.05;
   end record;

   package Float_NV is new Novram.Slots
     (Item => Float, Kind => Novram.Kind_Float);
   package U32_NV is new Novram.Slots
     (Item => Interfaces.Unsigned_32, Kind => Novram.Kind_U32);
   package Bool_NV is new Novram.Slots
     (Item => Boolean, Kind => Novram.Kind_Bool);
   package Pid_NV is new Novram.Slots
     (Item => Pid_Gains, Kind => Novram.Kind_Record);

   Oven_Setpoint : Float_NV.Variable;
   Pid           : Pid_NV.Variable;
   Sample_Period : U32_NV.Variable;
   Heater_Enable : Bool_NV.Variable;

end Demo_Vars;
