------------------------------------------------------------------------------
--  Console commands for toolkit.novram.
--
--  An application that stores values with toolkit.novram can offer the same
--  nv commands as 12_novram:
--
--    toolkit.novram.Initialize ("disco");
--    if not toolkit.novram.cli.Register then
--       toolkit.cli.Put_Line ("could not register nv");
--    end if;
--
--  Register attaches "nv" through toolkit.cli.cmd.Register. The USART1
--  console and the built-in commands stay in toolkit.cli. Projects that
--  never call Register keep the previous CLI behaviour.
--
--  get and set work from the slot kind and payload, not from any one
--  application's variable names. Scalars use Float, Unsigned_32,
--  Integer_32, or Boolean text. A record prints as packed fields unless
--  the application installed a typed image with Set_Text_Codec, and set
--  accepts packed field values (for example two floats) or hex bytes.
------------------------------------------------------------------------------

package toolkit.novram.cli is
   pragma SPARK_Mode (Off);

   function Register return Boolean;
   --  True when "nv" is stored with toolkit.cli.cmd.Register.

   procedure Put_Help;
   --  Detailed nv subcommand list. Also printed by "nv help" and by an
   --  unknown nv subcommand.

   procedure Execute (Line : String);
   --  Action registered for "nv". Line is the full input, including "nv".
end toolkit.novram.cli;
