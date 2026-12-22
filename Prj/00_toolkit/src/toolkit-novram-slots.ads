------------------------------------------------------------------------------
--  One instantiation per type. Each variable is an object, not a package.
--
--    package Float_NV is new toolkit.novram.slots (Item => Float, Kind => Kind_Float);
--    Oven_Setpoint : Float_NV.Variable;
--    ...
--    Float_NV.Bind (Oven_Setpoint, "oven_sp", 180.0);
--    Target := Oven_Setpoint.Value;
--    Oven_Setpoint.Set (200.0);
--
--  Item may be a scalar or a definite record. The whole value is one slot
--  and has one CRC. Bind before toolkit.novram.Initialize.
------------------------------------------------------------------------------

generic
   type Item is private;
   Kind : Value_Kind := Kind_Raw;
package toolkit.novram.slots is
   pragma SPARK_Mode (Off);

   type Variable is tagged limited private;

   procedure Bind
     (This    : in out Variable;
      Key     : String;
      Default : Item);

   function Value (This : in out Variable) return Item;
   procedure Set (This : in out Variable; To : Item);
   function Last_Status (This : Variable) return Slot_Status;
   function Id (This : Variable) return Slot_Id;
   function Name (This : Variable) return String;

private
   type Variable is tagged limited record
      Slot : Slot_Id := 0;
   end record;
end toolkit.novram.slots;
