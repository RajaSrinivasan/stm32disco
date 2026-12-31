package toolkit.cli.cmd is
   pragma SPARK_Mode (Off);

   --  Project command support
   --  -----------------------
   --  toolkit.cli owns the USART1 console and toolkit.cli.Service_Type reads
   --  each line and calls Execute. Built-in commands (help, version, random,
   --  date, time, led, crc, i2c, memuse, memcrc) stay in this package.
   --  A project adds its own commands by registering a name, a help line,
   --  and an action procedure.
   --  Execute runs a built-in when the first token matches one; otherwise it
   --  looks up a registered project command. help lists the built-in commands
   --  and then every registered project command.
   --
   --  Existing applications that never call Register keep the previous CLI
   --  behaviour: the same built-in commands, the same help text, and the same
   --  "Unknown command" path.
   --
   --  The action receives the full input line, including the command name, so
   --  it can parse subcommands and arguments. Use Next_Token to walk tokens
   --  and toolkit.cli.Put / Put_Line to reply on the console.
   --
   --  Register from a library-level procedure. Nested procedures need
   --  Unrestricted_Access and are a poor fit for this runtime. Register during
   --  elaboration or at the start of the application. The table may be updated
   --  while the CLI service task is running.
   --
   --  Example for a project that wants an "nv" command:
   --
   --    procedure Nv_Command (Line : String) is
   --       Cursor   : Integer := Line'First;
   --       From, To : Integer;
   --    begin
   --       toolkit.cli.cmd.Next_Token (Line, Cursor, From, To);  --  "nv"
   --       toolkit.cli.cmd.Next_Token (Line, Cursor, From, To);  --  subcommand
   --       --  handle Line (From .. To), then reply with toolkit.cli.Put_Line
   --    end Nv_Command;
   --
   --    if not toolkit.cli.cmd.Register
   --         (Name   => "nv",
   --          Help   => "nv list|get|set  non-volatile variables",
   --          Action => Nv_Command'Access)
   --    then
   --       toolkit.cli.Put_Line ("could not register nv");
   --    end if;
   --
   --  with toolkit.services still starts the CLI task. A project may also
   --  declare its own toolkit.cli.Service_Type, or call Execute from its own
   --  loop after toolkit.cli.Initialize.

   type Action_Procedure is access procedure (Line : String);

   Max_Registered_Commands : constant := 16;
   Max_Command_Name        : constant := 16;
   Max_Command_Help        : constant := 72;

   function Register
     (Name   : String;
      Help   : String;
      Action : Action_Procedure) return Boolean;
   --  True when the command is stored. False when Name is empty, longer than
   --  Max_Command_Name, or contains a space; Help is longer than
   --  Max_Command_Help; Action is null; Name matches a built-in command;
   --  Name is already registered; or the table already holds
   --  Max_Registered_Commands entries.

   procedure Next_Token
     (Line   : String;
      Cursor : in out Integer;
      From   : out Integer;
      To     : out Integer);
   --  Advance Cursor over spaces and return the next token in Line (From .. To).
   --  Start with Cursor = Line'First. When no token remains, From = Line'Last + 1
   --  and To < From.

   procedure Execute (Req : String);
end toolkit.cli.cmd;
