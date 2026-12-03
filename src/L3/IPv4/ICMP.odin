package L3

import "core:log"
import "../../utils"
import "core:slice"
import "core:mem"


icmp_header : struct #packed {
    msg_type: u8,     // 8 is reply, 0 is request
    code: u8,       // 0 for Echo
    checksum: u16be,
    identifier: u16be,
    sequence: u16be,
}






icmp_type:: proc(icmp_packet:[]u8){
	switch (icmp_packet[0]){
		case 0:
			log.info("ICMP Echo Request")
		case 3:
			log.info("Destination Unreachable")
		case 8:
			log.info("Echo Reply")
			handle_icmp_request(icmp_packet)
	}
}

handle_icmp_request :: proc(request_data: []u8) {
    // 1. Extract the fields we need from the incoming request
    req_id := slice.to_type(request_data[4:6], u16be)
    req_seq := slice.to_type(request_data[6:8], u16be)

    // 2. Create the REPLY struct using a Struct Literal
    icmp_header = {
        msg_type = 0x00,          // 0 = Echo Reply
        code     = 0x00,
        checksum = 0x0000,        // MUST be zero for the math!
        identifier = req_id,
        sequence   = req_seq,
    }

    // 3. Serialize the header
    header_bytes := utils.serialize_struct(&icmp_header)

    // 4. Build the full ICMP payload buffer (Header + Original Data)
    // We need the original data because the checksum covers the payload too!
    total_len := len(request_data)
    full_icmp_buf: [1500]u8
    payload := request_data[8:]

    // Copy the 8-byte header
    mem.copy(&full_icmp_buf[0], &header_bytes, 8)
    // Copy the payload (everything after the first 8 bytes of the request)
    mem.copy(&full_icmp_buf[8], &payload, total_len - 8)

    // 5. Calculate the checksum over the ENTIRE buffer
    new_checksum := utils.calculate_internet_checksum(full_icmp_buf[:total_len])

    // 6. Update the struct with the real checksum and serialize again
    icmp_header.checksum = new_checksum
    final_header_bytes := utils.serialize_struct(&icmp_header)

    log.info("ICMP Reply prepared. Checksum: 0x%x", new_checksum)

    // TODO: Now you combine `final_header_bytes` and `request_data[8:]`
    // wrap them in IPv4/Eth headers, and send!
}
