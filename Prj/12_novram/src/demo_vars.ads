with Interfaces; use Interfaces;
with Novram;
with Novram.Variable;

--  Sample setpoints and tuning parameters persisted across reset.
package Demo_Vars is

   package Oven_Setpoint is new Novram.Variable
     (Item => Float, Default_Value => 180.0, Key => "oven_sp",
      Kind => Novram.Kind_Float);

   package Pid_Kp is new Novram.Variable
     (Item => Float, Default_Value => 1.25, Key => "pid_kp",
      Kind => Novram.Kind_Float);

   package Pid_Ki is new Novram.Variable
     (Item => Float, Default_Value => 0.05, Key => "pid_ki",
      Kind => Novram.Kind_Float);

   package Sample_Period_Ms is new Novram.Variable
     (Item => Unsigned_32, Default_Value => 100, Key => "period_ms",
      Kind => Novram.Kind_U32);

   package Heater_Enable is new Novram.Variable
     (Item => Boolean, Default_Value => False, Key => "heater_en",
      Kind => Novram.Kind_Bool);

end Demo_Vars;
