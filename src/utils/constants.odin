package utils

import "core:log"
import "core:os"

CONF_STRING : string
MY_IP : [4]u8
MY_MAC : [6]u8
MY_IPV6 : [8]u16be
ALLOW_IPV6 : bool
ALLOW_IPV4 : bool

//General constants
ZERO_IP := [4]u8{0,0,0,0}

set_constants :: proc (){
	log.info("Loading config file")
    ok_load : bool
    CONF_STRING,ok_load = load_file()
    if !ok_load {
    	log.fatal("Cannot load config file, exiting")
        os.exit(1)
    }


    ip := read_key("IP",CONF_STRING)
    mac := read_key("MAC",CONF_STRING)
    ipv6 := read_key("IPv6",CONF_STRING)
    allowIPv6 := read_key("AllowIPv6",CONF_STRING)
    allowIPv4 := read_key("AllowIPv4",CONF_STRING)

    log.infof("ip adress as configured is %s",ip)
    log.infof("mac adress as configured is %s",mac)
    log.infof("ipv6 adress as configured is %s",ipv6)

    conv_ok : bool
    MY_IP,conv_ok = convert_dd(ip)
    log.infof("converted ip address is %v",MY_IP)

    MY_MAC,conv_ok = convert_mac(mac)
    log.infof("converted mac address is %v",MY_MAC)

    MY_IPV6,conv_ok = convert_ipv6(ipv6)
    log.infof("converted ipv6 address is %v",MY_IPV6)

    if allowIPv4 == "true" {
    	ALLOW_IPV4 = true
    } else{
    	ALLOW_IPV4 = false
    }

    if allowIPv6 == "true" {
    	ALLOW_IPV6 = true
    }else{
    	ALLOW_IPV6 = false
    }
}
