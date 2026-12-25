 // In a new file, maybe src/services/forwarding.odin
 package services

 import "../../utils"
 import "../../tap"
 import "core:log"
 import "core:mem"

 // This function decides: Do I handle it, or does the Kernel?
 handle_port_decision :: proc(
     dst_ip: [4]u8,
     dst_port: u16be,
     src_port: u16be
     src_ip: [4]u8,
     src_mac: [6]u8,
     payload: []u8,
     protocol: u8 // 17 for UDP, 6 for TCP
 ) {
     // 1. Check if it's for OUR stack (Local Services)
     if dst_ip == utils.MY_IP {
         switch dst_port {
             case 7:
                 log.info("Local Service: ECHO")
                 handle_echo(payload, src_port, src_ip, src_mac) // Your existing echo logic
             case 53:
                 log.info("Local Service: DNS (Stub)")
             default:
                 // It's for our IP, but we don't have a service for this port.
                 // We can either drop it or send it to the kernel anyway.
                 forward_to_kernel(dst_ip, dst_port, src_ip, src_mac, payload, protocol)
         }
     } else {
         // 2. It's NOT for our IP (e.g., broadcast or another device)
         // For now, let's just forward everything else to the kernel too.
         forward_to_kernel(dst_ip, dst_port, src_ip, src_mac, payload, protocol)
     }
 }

 forward_to_kernel :: proc(
     dst_ip: [4]u8,
     dst_port: u16be,
     src_ip: [4]u8,
     src_mac: [6]u8,
     payload: []u8,
     protocol: u8
 ) {
     log.infof("Forwarding Port %d to Kernel", dst_port)

     // TODO: Reconstruct the full packet (Eth + IP + L4 Header + Payload)
     // and write it back to tap0 with the Destination MAC set to the Kernel's MAC.
 }
