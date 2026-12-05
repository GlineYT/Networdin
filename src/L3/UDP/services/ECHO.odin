package services

import "core:log"
import"core:mem"
import "../../../utils"

handle_echo :: proc(payload: []u8, src_port: u16be,src_ip: [4]u8, src_mac: [6]u8){
	udp_header : struct #packed {
		  source_port : u16be, // port no of sender
		  destination_port : u16be, // port no of reciever
		  len : u16be, // length in bytes of the entire UDP packet
		  checksum : u16be,
	}

 	log.info("Echo Service: Sending reply...")

    // * 1. Build UDP Header (Swap Ports!)
    udp_header = {
        source_port = 7,             // We are now the source (Port 7)
        destination_port = src_port,      // Send back to where it came from
        len   = u16be(8 + len(payload)),
        checksum = 0x0000,        //TODO: Hash with pseudo-header
    }

    udp_bytes := utils.serialize_struct(&udp_header)

    // * 2. Combine UDP Header + Payload
    total_udp_len := 8 + len(payload)
    udp_packet : [1500]u8
    mem.copy(&udp_packet[0], &udp_bytes[0], 8)
    mem.copy(&udp_packet[8], &payload[0], len(payload))

    // * 3. Send it out
    send_udp_reply(udp_packet[:total_udp_len], src_ip, src_mac)

}
