

with gnat.source_info ;

package support is
    bd : constant String := gnat.source_info.Compilation_Date ;
    bt : constant String := gnat.source_info.Compilation_Time ;
end support;
