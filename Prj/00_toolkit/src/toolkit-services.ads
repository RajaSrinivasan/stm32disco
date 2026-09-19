with toolkit.led.health;
pragma Elaborate (toolkit.led.health);

with toolkit.cli;

package toolkit.services is
   pragma SPARK_Mode (Off);
   pragma Elaborate_Body;
   cli_service : toolkit.cli.Service_Type;

end toolkit.services;
