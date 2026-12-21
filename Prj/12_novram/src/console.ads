package Console is
   pragma SPARK_Mode (Off);

   procedure Initialize;
   procedure Put (This : String);
   procedure New_Line;
   procedure Put_Line (This : String);
   function Receive return String;

end Console;
