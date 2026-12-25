package IPv6

import "core:slice"
import "core:log"
import "../../L4/UDP"



 parse_ipv6 :: proc(frame : []u8){

	ipv6_Header : struct #packed {
     version_tc : u32be, // 4 bits ver, 8 bits TC, 20 bits flow
     payload_len : u16be,
     next_header : u8,
     hop_limit : u8,
     src_ip : [16]u8,
     dst_ip : [16]u8,
     }


 	v6packet := frame[14:]
 	ipv6_Header.version_tc = 0x60000000
  	ipv6_Header.payload_len = slice.to_type(v6packet[4:6],u16be)
   	ipv6_Header.next_header = v6packet[7]
    ipv6_Header.hop_limit = v6packet[8]
    ipv6_Header.src_ip = slice.to_type(v6packet[8:24],[16]u8)
    ipv6_Header.dst_ip = slice.to_type(v6packet[24:40],[16]u8)

    log.infof(
        "IPv6 Header: VerTC=%x | PayloadLen=%d | NextHeader=%d | HopLimit=%d",
        ipv6_Header.version_tc,
        ipv6_Header.payload_len,
        ipv6_Header.next_header,
        ipv6_Header.hop_limit
    )
    log.infof("Source address %x ",ipv6_Header.src_ip)
    log.infof("Source address %x ",ipv6_Header.dst_ip)

    if ipv6_Header.next_header == 58 { // ICMPv6
        log.info("Packet is ICMPv6")
        //handle_icmpv6(v6packet[40:]) // Skip the 40-byte IPv6 header
    } else if ipv6_Header.next_header == 1 { // HOPOPT (likely leading to ICMPv6)
        log.info("Packet has Hop-by-Hop options (skipping for now)")
    } else {
        log.warnf("Unknown IPv6 Next Header: %d", ipv6_Header.next_header)
    }


 }
