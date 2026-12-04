package consts


ethernet_header : struct #packed {
    dst_mac: [6]u8,
    src_mac: [6]u8,
    ethertype: u16be,
}
