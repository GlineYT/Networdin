package UDP

import "core:slice"
import "core:log"
import "../services"


handle_udp :: proc(udp_datagram : []u8,src_ip: [4]u8, src_mac: [6]u8){

  udp_header : struct #packed {
	  source_port : u16be, // port no of sender
	  destination_port : u16be, // port no of reciever
	  len : u16be, // length in bytes of the entire UDP packet
	  checksum : u16be,
  }

  udp_header.source_port = slice.to_type(udp_datagram[0:2],u16be)
  udp_header.destination_port = slice.to_type(udp_datagram[2:4],u16be)
  udp_header.len = slice.to_type(udp_datagram[4:6],u16be)
  udp_header.checksum = slice.to_type(udp_datagram[6:8],u16be)

  log.info("=== UDP DATAGRAM ===")
  log.infof("=== SOURCE PORT: %d ",udp_header.source_port)
  log.infof("=== DESTINATION PORT: %d ",udp_header.destination_port)
  log.infof("=== DATAGRAM LENGTH: %x ",udp_header.len)
  log.infof("=== CHECKSUM: %x",udp_header.checksum)
  log.info("=====================")

  datagram_data := udp_datagram[8:]
  services.dispatch_udp_datagram(datagram_data,udp_header.destination_port,udp_header.source_port,src_ip,src_mac)
}
