package utils

// * Utility to calculate checksums

calculate_internet_checksum :: proc(data: []u8) -> u16be {
	// * Calculates one's complement IP checksum
    sum: u32 = 0

    // Sum 16-bit words
    for words := 0; words < len(data);words += 2 {
        // Handle odd-length buffers by padding with 0 on the right
        word: u16 = u16(data[words]) << 8
        if words + 1 < len(data) {
            word |= u16(data[words+1])
        }
        sum += u32(word)
    }

    // Fold 32-bit sum into 16 bits
    for (sum >> 16) != 0 {
        sum = (sum & 0xFFFF) + (sum >> 16)
    }

    // One's complement
    return u16be(~sum)
}
