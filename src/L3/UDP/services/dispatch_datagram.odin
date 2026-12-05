package services

import "core:log"

dispatch_udp_datagram::proc(datagram_data : []u8,dst_port: u16be,src_port: u16be,src_ip: [4]u8, src_mac: [6]u8){
	log.info("Dispatching for port %d",dst_port)
	switch dst_port	{
	case 7:
		log.info("ECHO protocol requested")
		handle_echo(datagram_data,src_port,src_ip,src_mac)
	}


}
