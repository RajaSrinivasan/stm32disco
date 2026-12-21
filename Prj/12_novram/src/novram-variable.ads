------------------------------------------------------------------------------
--  Declare a non-volatile variable:
--
--    package Oven_Setpoint is new Novram.Variable
--      (Item => Float, Default_Value => 180.0, Key => "oven_sp",
--       Kind => Kind_Float);
--
--    Target := Oven_Setpoint.Value;   --  CRC verified
--    Oven_Setpoint.Set (200.0);       --  new CRC, Flash commit
------------------------------------------------------------------------------

generic
   type Item is private;
   Default_Value : Item;
   Key : String;
   Kind : Value_Kind := Kind_Raw;
package Novram.Variable is
   pragma Elaborate_Body;

   function Value return Item;
   procedure Set (To : Item);
   function Last_Status return Slot_Status;
   function Id return Slot_Id;
   function Name return String;

end Novram.Variable;
