package services

import "../../../data"
import "../../../utils"
import "core:mem"
import "../../../tap"

send_udp_reply :: proc(udp_payload: []u8, dst_ip: [4]u8, dst_mac: [6]u8) {
	// * IPv4 packet struct

	ip_header := data.ip_header{
  		vihl = 0x45,
        tos = 0x00,
        total_length = u16be(20 + len(udp_payload)),
        identification = 0x0000,
        flags_frag = 0x4000,
        ttl = 64,
        protocol = 17,
        checksum = 0x0000,
        src_ip = utils.MY_IP,
        dst_ip = dst_ip,
	}

 	// * 2. Serialize to a LOCAL array to ensure memory safety
    ip_bytes: [20]u8
    mem.copy(&ip_bytes[0], &ip_header, 20) // Assuming struct is packed and 20 bytes


    // * 3. Calculate Checksum
    ip_sum := utils.calculate_internet_checksum(ip_bytes[:])

    // * 4. Update the checksum in the array directly (Big-Endian)
    ip_bytes[10] = u8(ip_sum >> 8)
    ip_bytes[11] = u8(ip_sum & 0xFF)

    // * 5. Build Ethernet Header
    eth_header := data.ethernet_frame{
	    dst_mac = dst_mac,
	    src_mac = utils.MY_MAC,
	    ethertype = 0x0800,
    }

    eth_bytes: [14]u8
    mem.copy(&eth_bytes[0], &eth_header, 14)

    // * 6. Assemble the Frame
    total_len := 14 + 20 + len(udp_payload)
    frame: [1514]u8

    mem.copy(&frame[0], &eth_bytes[0], 14)
    mem.copy(&frame[14], &ip_bytes[0], 20)
    mem.copy(&frame[34], &udp_payload[0], len(udp_payload))

    tap.write_tap(frame[:total_len])

}
