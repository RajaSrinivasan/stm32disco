with System;

package body toolkit.novram.slots is
   pragma SPARK_Mode (Off);
   use type Slot_Id;

   Item_Bytes : constant Natural := (Item'Size + 7) / 8;

   procedure Bind
     (This    : in out Variable;
      Key     : String;
      Default : Item)
   is
      Copy : aliased Item := Default;
      Id   : Slot_Id;
   begin
      Register
        (Key          => Key,
         Kind         => Kind,
         Default_Addr => Copy'Address,
         Length       => Item_Bytes,
         Slot         => Id);
      This.Slot := Id;
   end Bind;

   function Value (This : in out Variable) return Item is
      Result  : Item;
      Status  : Slot_Status;
      Overlay : Item;
      for Overlay'Address use Result'Address;
      pragma Import (Ada, Overlay);
   begin
      if This.Slot = 0 then
         raise Program_Error with "unbound NOVRAM variable";
      end if;
      Recall (This.Slot, Result'Address, Item_Bytes, Status);
      return Overlay;
   end Value;

   procedure Set (This : in out Variable; To : Item) is
      Copy   : aliased Item := To;
      Status : Slot_Status;
   begin
      if This.Slot = 0 then
         raise Program_Error with "unbound NOVRAM variable";
      end if;
      Commit_Value (This.Slot, Copy'Address, Item_Bytes, Status);
   end Set;

   function Last_Status (This : Variable) return Slot_Status is
     (Status_Of (This.Slot));

   function Id (This : Variable) return Slot_Id is (This.Slot);

   function Name (This : Variable) return String is (Key_Of (This.Slot));

end toolkit.novram.slots;
