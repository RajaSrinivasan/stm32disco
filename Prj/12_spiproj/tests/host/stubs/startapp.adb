with Sim;
with FlashProg;

package body StartApp is

   function Installed return Boolean is
      Origin : constant Unsigned_32 := FlashProg.App_Origin;
      Limit  : constant Unsigned_32 := Origin + FlashProg.App_Length;
      SP     : constant Unsigned_32 := FlashProg.Word_At (Origin);
      Reset  : constant Unsigned_32 := FlashProg.Word_At (Origin + 4);
      Target : constant Unsigned_32 := Reset and 16#FFFF_FFFE#;
   begin
      if SP < 16#2000_0008# or else SP > 16#2002_0000#
        or else SP mod 8 /= 0 or else Reset mod 2 = 0
      then
         return False;
      end if;
      return Target >= Origin and then Target < Limit;
   end Installed;

   procedure Jump (Origin : Unsigned_32; Switched : out Boolean) is
   begin
      Switched := True;
      Sim.Finish ("JUMP", 0);
   end Jump;

end StartApp;
