with Message_Buffers;

package Toolkit.Logs is
   pragma SPARK_Mode (Off);
   pragma Elaborate_Body;
   subtype message_level_type is Natural;

   CRITICAL      : constant message_level_type := 10;
   ERROR         : constant message_level_type := 20;
   WARNING       : constant message_level_type := 30;
   INFORMATIONAL : constant message_level_type := 40;
   function Image (level : message_level_type) return String;

   subtype Source_Name_Type is String (1 .. 6);
   Default_Source_Name : Source_Name_Type := (others => '.');

   -- codemd: begin segment=logintf caption="Logging interface"
   procedure Put_Line (This : String);

   protected Logger

     with Priority => System.Priority'Last
   is
      -- Application interface. Enables different tasks to send logs without
      -- interfering with each other. The entry serializes the access to this
      -- object or facility
      entry Put_Line
        (this     : String;
         level    : message_level_type := INFORMATIONAL;
         source   : Source_Name_Type := Default_Source_Name;
         fieldsep : Character := ' ');

      -- Used only by the owner of the channel ie the log record generator.
      -- Still need to coordiate access to the channel. The entry ensures that
      entry Get
        (msg    : in out Message_Buffers.Message;
         level  : out message_level_type;
         source : out Source_Name_Type);

   private
      initialized : Boolean := False;
      -- codemd: end

      ml : message_level_type := message_level_type'last;
      buffer : String (1 .. 128);
      payloadlen : Natural := 0;
      src : Source_Name_Type;

   end Logger;

   task type Service_Type;

end Toolkit.Logs;
