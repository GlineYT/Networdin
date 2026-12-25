package L3

import "core:slice"
import "core:log"
import "../../L4/UDP"

// * IPv4 packet dispatch
// * Protocol constants
ICMP:u8 = 1	// Internet Control Message Protocol
IGMP:u8 = 2 // Internet Group Management Protocol
TCP:u8 = 6	// Transmission Control Protocol
UDP_P:u8 = 17 // User Datagram Protocol
ENCAP:u8 = 41 // IPv6 encapsulation
OSPF:u8 = 89 // Open Shortest Path First
SCTP:u8 = 132 // Stream Control Transmission Protocol

// * IPv4 packet struct
ip_header : struct #packed {
	vihl : u8, 	     // version & header length
	tos : u8,	    // type of service
	total_length : u16be,  // total data + headers len
	identification : u16be,	  // identification number
	flags_frag : u16be,	// fragment offset & flags: set if first/last frag in frame,
	ttl : u8,	       // Time To Live
	protocol : u8,   // protocol number (e.g.1 - ICMP, 2-IGMP...),
	checksum : u16be,// Checksum of data + headers.
	src_ip : [4]u8, // IPv4 source IP
	dst_ip: [4]u8, // destination ip
}

dispatch_ipv4 :: proc(frame:[]u8) {
	packet := frame[14:]
	payl_type := packet[9] // Protocol number in IPv4 header
	src_ip := slice.to_type(packet[12:16],[4]u8)
	src_mac := slice.to_type(frame[0:6],[6]u8)
	log.info("Dispatching packet type:",payl_type)
	// * Dispatch based on the protocol number in the header
	if payl_type == ICMP {
		log.info("Packet is ICMP")
		icmp_packet := packet[20:] // Offset by the header lenght
		icmp_type(icmp_packet,src_ip,src_mac)
	} else if payl_type == IGMP {
		log.info("Packet is IGMP")
	} else if payl_type == TCP {
		log.info("Packet is TCP")
	} else if payl_type == UDP_P {
		log.info("Packet is UDP")
		udp_datagram := packet[20:]
		UDP.handle_udp(udp_datagram,src_ip,src_mac)
	} else {
		log.warnf("Unknown Packet Type for %v",payl_type)
		return
	}
}
