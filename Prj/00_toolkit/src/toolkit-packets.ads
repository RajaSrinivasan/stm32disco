--  Board-facing name for the shared packet implementation in Packet_IO.
--  Host tools use the same code through the pkts rename.
with Packet_IO;
pragma Elaborate_All (Packet_IO);
package Toolkit.Packets renames Packet_IO;
