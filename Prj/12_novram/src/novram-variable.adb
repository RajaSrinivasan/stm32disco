with System;

package body Novram.Variable is

   Default_Copy : aliased Item := Default_Value;
   Shadow       : aliased Item := Default_Value;
   Slot         : Slot_Id := 0;
   Status       : Slot_Status := Uninitialized;

   Item_Bytes : constant Natural := (Item'Size + 7) / 8;

   function Value return Item is
   begin
      Recall (Slot, Shadow'Address, Item_Bytes, Status);
      return Shadow;
   end Value;

   procedure Set (To : Item) is
   begin
      Shadow := To;
      Commit_Value (Slot, Shadow'Address, Item_Bytes, Status);
   end Set;

   function Last_Status return Slot_Status is (Status);
   function Id return Slot_Id is (Slot);
   function Name return String is (Key);

begin
   Register
     (Key          => Key,
      Kind         => Kind,
      Default_Addr => Default_Copy'Address,
      Shadow_Addr  => Shadow'Address,
      Length       => Item_Bytes,
      Slot         => Slot);
end Novram.Variable;
