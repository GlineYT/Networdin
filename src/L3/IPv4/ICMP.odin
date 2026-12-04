package L3

import "core:log"
import "../../utils"
import "core:slice"
import "core:mem"
import "../../CONSTS"
import "../../tap"

icmp_header : struct #packed {
    msg_type: u8,     // 8 is reply, 0 is request
    code: u8,       // 0 for Echo
    checksum: u16be,
    identifier: u16be,
    sequence: u16be,
}






icmp_type:: proc(icmp_packet:[]u8,src_ip: [4]u8,src_mac:[6]u8){
	switch (icmp_packet[0]){
		case 0:
			log.info("ICMP Echo Request")
		case 3:
			log.info("Destination Unreachable")
		case 8:
			log.info("Echo Reply")
			handle_icmp_request(icmp_packet,src_ip,src_mac)
	}
}

handle_icmp_request :: proc(request_data: []u8, src_ip: [4]u8, src_mac: [6]u8) {
    // * 1. Create a buffer for the FULL reply (Header + Original Data)
    total_len := len(request_data)
    reply_buf: [1500]u8

    // Copy the entire incoming request (Header + Data)
    mem.copy(&reply_buf[0], &request_data[0], total_len)

    // * 2. Modify the header fields in the buffer
    reply_buf[0] = 0x00 // Type: Echo Reply
    reply_buf[1] = 0x00 // Code: 0

    // * 3. Zero out the checksum field (bytes 2 and 3)
    reply_buf[2] = 0
    reply_buf[3] = 0

    // * 4. Calculate checksum over the ZEROED buffer
    new_checksum := utils.calculate_internet_checksum(reply_buf[:total_len])

    // * 5. Write the checksum back (Big-Endian)
    reply_buf[2] = u8(new_checksum >> 8)
    reply_buf[3] = u8(new_checksum & 0xFF)

    log.infof("ICMP Reply prepared. Checksum: 0x%x", new_checksum)

    // * 6. Send the FULL buffer (Header + Data)
    send_icmp_reply(
        reply_buf[:total_len], // Pass the whole thing!
        utils.MY_IP,           // Your IP
        src_ip,                // The IP that sent you the request
        utils.MY_MAC,          // Your MAC
        src_mac                // The MAC that sent you the request
    )
}

send_icmp_reply :: proc(icmp_payload: []u8, src_ip: [4]u8, dst_ip: [4]u8, src_mac: [6]u8, dst_mac: [6]u8) {

    // 1. Build IPv4 Header
    ip_header = {
        vihl = 0x45,
        tos = 0x00,
        total_length = u16be(20 + len(icmp_payload)),
        identification = 0x0000,
        flags_frag = 0x4000,
        ttl = 64,
        protocol = 1,
        checksum = 0x0000,
        src_ip = src_ip,
        dst_ip = dst_ip,
    }

    // 2. Serialize to a LOCAL array to ensure memory safety
    ip_bytes: [20]u8
    mem.copy(&ip_bytes[0], &ip_header, 20) // Assuming struct is packed and 20 bytes

    // 3. Calculate Checksum
    ip_sum := utils.calculate_internet_checksum(ip_bytes[:])

    // 4. Update the checksum in the array directly (Big-Endian)
    ip_bytes[10] = u8(ip_sum >> 8)
    ip_bytes[11] = u8(ip_sum & 0xFF)

    // 5. Build Ethernet Header
    eth_header : struct #packed {
        dst_mac: [6]u8,
        src_mac: [6]u8,
        ethertype: u16be,
    }


    eth_header={
        dst_mac = dst_mac,
        src_mac = src_mac,
        ethertype = 0x0800,
    }
    eth_bytes: [14]u8
    mem.copy(&eth_bytes[0], &eth_header, 14)

    // 6. Assemble the Frame
    total_len := 14 + 20 + len(icmp_payload)
    frame: [1514]u8

    mem.copy(&frame[0], &eth_bytes[0], 14)
    mem.copy(&frame[14], &ip_bytes[0], 20)
    mem.copy(&frame[34], &icmp_payload[0], len(icmp_payload))

    tap.write_tap(frame[:total_len])
}
