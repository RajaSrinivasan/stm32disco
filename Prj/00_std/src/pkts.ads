--  Host-facing name for the shared packet implementation in Packet_IO.
--  The microcontroller uses the same code through Toolkit.Packets.
with Packet_IO;
pragma Elaborate_All (Packet_IO);
package pkts renames Packet_IO;
