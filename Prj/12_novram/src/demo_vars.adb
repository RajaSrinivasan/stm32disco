package body Demo_Vars is

   function Pid_Image (Slot : toolkit.novram.Slot_Id) return String is
      pragma Unreferenced (Slot);
   begin
      return Pid.Value'Image;
   end Pid_Image;

begin
   Float_NV.Bind (Oven_Setpoint, "oven_sp", 180.0);
   Pid_NV.Bind (Pid, "pid", (Kp => 1.25, Ki => 0.05));
   U32_NV.Bind (Sample_Period, "period_ms", 100);
   Bool_NV.Bind (Heater_Enable, "heater_en", False);
end Demo_Vars;
