package data

// * IPv4 packet struct
ip_header :: struct #packed {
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
