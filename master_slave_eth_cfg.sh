#!/system/bin/sh

IP_OP="/system/bin/ip"
DEVMEM="/system/bin/devmem"
IP_FIRE="/system/bin/iptables"

#MASTER_AP_ETH_IP_ADDR="198.18.34.2"
#MASTER_AP_ETH_NETMASK="255.255.0.0"
SLAVE_AP_ETH_IP_ADDR="198.18.34.15"
SLAVE_AP_ETH_NETMASK="255.255.0.0"

PHY_ETH_NAME="eth0"


PHY_ETH1_NAME="eth1"
SLAVE_AP_ETH1_IP_ADDR="198.18.32.20"
SLAVE_AP_ETH1_NETMASK="255.255.255.0"

PHY_VNET_NAME="vnetap0"
SLAVE_AP_VNET_IP_ADDR="198.18.34.14"
SLAVE_AP_VNET_NETMASK="255.255.255.0"

LOG_TAG="DebugAddRoute"
LOG_NAME="${0}:"

init_ecarx_show_log()
{
 log -t $LOG_TAG -p i "$LOG_NAME $@"
}


init_ecarx_show_log "######  ecarx eth start..."

#$IP_OP route add default dev eth0 table local
#sleep 0.1

#指定动态分配的port口范围
echo "53251 60999">/proc/sys/net/ipv4/ip_local_port_range
init_ecarx_show_log "dynamically allocated port 53521  60999"

##eth1
for RETRY in `seq 1 10`
do
eth1_addr=$(ifconfig $PHY_ETH1_NAME | grep "$SLAVE_AP_ETH1_IP_ADDR")
    if [ ! -z "$eth1_addr" ]
    then
        init_ecarx_show_log "### Up bridge $PHY_ETH1_NAME Success"
        init_ecarx_show_log  "ifconfig eth1: `ifconfig eth1`"
        init_ecarx_show_log "$PHY_ETH1_NAME setup Success,the IP Addr: "$eth1_addr""
        #echo "$PHY_ETH1_NAME setup Success,the IP Addr: "$eth1_addr""
        #echo "### Up bridge $PHY_ETH1_NAME Success"
        break
    else
        init_ecarx_show_log "retry set the $PHY_ETH1_NAME IP Addr"
        #echo "retry set the $PHY_ETH1_NAME IP Addr: cnt:$retry_cnt"
    ifconfig "$PHY_ETH1_NAME" "$SLAVE_AP_ETH1_IP_ADDR" netmask "$SLAVE_AP_ETH1_NETMASK" up
    fi
    sleep 0.01
done

##vnet
for RETRY in `seq 1 10`
do
    vnet_addr=$(ifconfig $PHY_VNET_NAME | grep "$SLAVE_AP_VNET_IP_ADDR")
    if [ ! -z "$vnet_addr" ]
    then
        init_ecarx_show_log "### Up bridge $PHY_VNET_NAME Success"
        init_ecarx_show_log  "ifconfig vnetap0: `ifconfig vnetap0`"
        init_ecarx_show_log "$PHY_VNET_NAME setup Success,the IP Addr: "$vnet_addr""
        #echo "$PHY_VNET_NAME setup Success,the IP Addr: "$vnet_addr""
        #echo "### Up bridge $PHY_VNET_NAME Success"
        break
    else
        init_ecarx_show_log "retry set the $PHY_VNET_NAME IP Addr"
        #echo "retry set the $PHY_VNET_NAME IP Addr: cnt:$retry_cnt"
    ifconfig "$PHY_VNET_NAME" "$SLAVE_AP_VNET_IP_ADDR" netmask "$SLAVE_AP_VNET_NETMASK" up
    fi
    sleep 0.01
done

## add route
ip rule delete table 2800
ip route flush table 2800
ip rule add to 198.18.35.2/32 table 2800 pri 2800
ip route add 198.18.35.2/32 dev eth0.5 table 2800
init_ecarx_show_log "add 198.18.35.2 success show table 2800 : `$IP_OP route show table 2800`"

ip rule delete table 2900
ip route flush table 2900
ip rule add to 198.18.34.13/32 table 2900 pri 2900
ip route add 198.18.34.13/32 dev vnetap0 table 2900
init_ecarx_show_log "add 198.18.34.13 success show table 2900 : `$IP_OP route show table 2900`"

ip rule delete table 3000
ip route flush table 3000
ip rule add to 198.18.32.19/32 table 3000 pri 3000
ip route add 198.18.32.19/32 dev eth1 table 3000
init_ecarx_show_log "add 198.18.32.19 success show table 3000 : `$IP_OP route show table 3000`"

ip rule delete table 3100
ip route flush table 3100
ip rule add to 198.18.34.0/24 table 3100 pri 3100
ip route add 198.18.34.0/24 dev eth0 table 3100
init_ecarx_show_log "add 198.18.34.0 success show table 3100 : `$IP_OP route show table 3100`"

ip rule delete table 3200
ip route flush table 3200
ip rule add to 198.18.0.0/16 table 3200 pri 3200
ip route add 198.18.0.0/16 dev eth0.11 table 3200
init_ecarx_show_log "198.18.0.0 success show table 3200 : `$IP_OP route show table 3200`"
init_ecarx_show_log "add route success"

ip_route_result_2800=$($IP_OP route show table 2800)
ip_route_result_2900=$($IP_OP route show table 2900)
ip_route_result_3000=$($IP_OP route show table 3000)
ip_route_result_3100=$($IP_OP route show table 3100)
ip_route_result_3200=$($IP_OP route show table 3200)
init_ecarx_show_log "show table 2800: $ip_route_result_2800"
init_ecarx_show_log "$show table 2900: $ip_route_result_2900"
init_ecarx_show_log "$show table 3000: $ip_route_result_3000"
init_ecarx_show_log "$show table 3100: $ip_route_result_3100"
init_ecarx_show_log "$show table 3200: $ip_route_result_3200"
for RETRY in `seq 1 100`
do
    if [[ $ip_route_result_2800 == "" ]] || [[ $ip_route_result_2900 == "" ]] || [[ $ip_route_result_3000 == "" ]] || [[ $ip_route_result_3100 == "" ]] || [[ $ip_route_result_3200 == "" ]]
    then
        ip rule delete table 2800
        ip route flush table 2800
        ip rule add to 198.18.35.2/32 table 2800 pri 2800
        ip route add 198.18.35.2/32 dev eth0.5 table 2800
        ip_route_result_2800=$($IP_OP route show table 2800)
        init_ecarx_show_log "add 198.18.35.2 success show table 2800 : `$IP_OP route show table 2800`"

        ip rule delete table 2900
        ip route flush table 2900
        ip rule add to 198.18.34.13/32 table 2900 pri 2900
        ip route add 198.18.34.13/32 dev vnetap0 table 2900
        ip_route_result_2900=$($IP_OP route show table 2900)
        init_ecarx_show_log "add 198.18.34.13 success show table 2900 : `$IP_OP route show table 2900`"

        ip rule delete table 3000
        ip route flush table 3000
        ip rule add to 198.18.32.19/32 table 3000 pri 3000
        ip route add 198.18.32.19/32 dev eth1 table 3000
        ip_route_result_3000=$($IP_OP route show table 3000)
        init_ecarx_show_log "add 198.18.32.19 success show table 3000 : `$IP_OP route show table 3000`"

        ip rule delete table 3100
        ip route flush table 3100
        ip rule add to 198.18.34.0/24 table 3100 pri 3100
        ip route add 198.18.34.0/24 dev eth0 table 3100
        ip_route_result_3100=$($IP_OP route show table 3100)
        init_ecarx_show_log "add 198.18.34.0 success show table 3100 : `$IP_OP route show table 3100`"

        ip rule delete table 3200
        ip route flush table 3200
        ip rule add to 198.18.0.0/16 table 3200 pri 3200
        ip route add 198.18.0.0/16 dev eth0.11 table 3200
        ip_route_result_3200=$($IP_OP route show table 3200)
        init_ecarx_show_log "add 198.18.0.0 success show table 3200 : `$IP_OP route show table 3200`"
        sleep 0.01
        init_ecarx_show_log "retry add route success"
    else
        init_ecarx_show_log "add route success,no need retry"
        break
    fi

done
init_ecarx_show_log "ip rule show  : `$IP_OP rule ls`"


echo 1 > /proc/sys/net/ipv4/tcp_tw_reuse


$IP_FIRE -N DROP_LOG
$IP_FIRE -A DROP_LOG -j LOG --log-prefix "ESAL"
$IP_FIRE -A DROP_LOG -j DROP

#禁止板载WiFi和车内网通信
# $IP_FIRE -I INPUT -s 192.168.0.0/16 -d 198.18.0.0/16 -j DROP_LOG
# $IP_FIRE -I OUTPUT -s 198.18.0.0/16 -d 192.168.0.0/16 -j DROP_LOG

#Blacklist e.g.: adb(5555), ssh(22), ftp(21), telnet(23), nc(10086), AUTOSAR dlt (3490), etc.
$IP_FIRE -I INPUT -p tcp --dport 21 -j DROP_LOG
$IP_FIRE -I INPUT -p udp --dport 21 -j DROP_LOG
$IP_FIRE -I INPUT -p tcp --dport 22 -j DROP_LOG
$IP_FIRE -I INPUT -p udp --dport 22 -j DROP_LOG
$IP_FIRE -I INPUT -p tcp --dport 23 -j DROP_LOG
$IP_FIRE -I INPUT -p udp --dport 23 -j DROP_LOG
$IP_FIRE -I INPUT -p tcp --dport 3490 -j DROP_LOG
$IP_FIRE -I INPUT -p udp --dport 3490 -j DROP_LOG
$IP_FIRE -I INPUT -p tcp --dport 5000 -j DROP_LOG
$IP_FIRE -I INPUT -p udp --dport 5000 -j DROP_LOG
$IP_FIRE -I INPUT -p tcp --dport 5555 -j DROP_LOG
$IP_FIRE -I INPUT -p udp --dport 5555 -j DROP_LOG
#$IP_FIRE -I INPUT -p tcp --dport 7000 -j DROP_LOG
#$IP_FIRE -I INPUT -p udp --dport 7000 -j DROP_LOG
$IP_FIRE -I INPUT -p tcp --dport 10086 -j DROP_LOG
$IP_FIRE -I INPUT -p udp --dport 10086 -j DROP_LOG
$IP_FIRE -I INPUT -p udp --dport 30490 -j ACCEPT
$IP_FIRE -I INPUT -p udp --dport 50001 -j ACCEPT
$IP_FIRE -I INPUT -p udp --dport 5353 -j ACCEPT
$IP_FIRE -I INPUT -p udp --dport 69 -j ACCEPT
$IP_FIRE -I INPUT -p udp --sport 69 -j ACCEPT
$IP_FIRE -I INPUT -s 198.18.34.1 -j ACCEPT
$IP_FIRE -I INPUT -s 198.18.34.2 -j ACCEPT
$IP_FIRE -I INPUT -s 127.0.0.1 -j ACCEPT
$IP_FIRE -I INPUT -s 198.18.32.1 -j ACCEPT
$IP_FIRE -I INPUT -s 198.18.32.17 -j ACCEPT
$IP_FIRE -I INPUT -s 198.18.32.19 -j ACCEPT

#防止同步包洪水(Sync Flood)
$IP_FIRE -A FORWARD -p tcp --syn -m limit --limit 50/s -j LOG --log-prefix "ESAL"
$IP_FIRE -A FORWARD -p tcp --syn -m limit --limit 50/s -j ACCEPT

#$IP_FIRE -N syn_flood
#$IP_FIRE -A syn_flood -p tcp -m limit --limit 5001/s --limit-burst 300 -j LOG --log-prefix "ESAL"
#$IP_FIRE -A syn_flood -p tcp -m limit --limit 5001/s --limit-burst 300 -j RETURN
#$IP_FIRE -A syn_flood -j DROP
#$IP_FIRE -A INPUT -p tcp --syn -j syn_flood


$IP_FIRE -A INPUT -s 0.0.0.0/24 -p tcp --syn -m connlimit --connlimit-above 50 -j LOG --log-prefix "ESAL"
$IP_FIRE -A INPUT -s 0.0.0.0/24 -p tcp --syn -m connlimit --connlimit-above 50 -j DROP

#防止各种端口扫描
$IP_FIRE -A FORWARD -p tcp --tcp-flags SYN,ACK,FIN,RST RST -m limit --limit 50/s -j LOG --log-prefix "ESAL"
$IP_FIRE -A FORWARD -p tcp --tcp-flags SYN,ACK,FIN,RST RST -m limit --limit 50/s -j ACCEPT
#Ping 洪水攻击(Ping of Death)
$IP_FIRE -A FORWARD -p icmp --icmp-type echo-request -m limit --limit 50/s -j LOG --log-prefix "ESAL"
$IP_FIRE -A FORWARD -p icmp --icmp-type echo-request -m limit --limit 50/s -j ACCEPT

#开始抓取网络log
setprop persist.service.logcatnetstate 1

#add cp access to network
echo 1 > /proc/sys/net/ipv4/ip_forward
iptables -t nat -I PREROUTING -i vnetap0 -p tcp --dport 80 -j DNAT --to-destination 198.18.32.17
iptables -t nat -I PREROUTING -i vnetap0 -p udp --dport 53 -j DNAT --to-destination 198.18.32.17
iptables -t nat -I POSTROUTING -s 198.18.34.13  -p tcp --dport 80 -j SNAT --to-source 198.18.34.15
iptables -t nat -I POSTROUTING -s 198.18.34.13  -p udp --dport 53 -j SNAT --to-source 198.18.34.15
iptables -D FORWARD 4

#add main table
ip rule add pref 9000 from all lookup main


#分配乐播投屏端口
iptables -t nat -I PREROUTING -i wlan1 -p tcp --dport 61001:61021 -j DNAT --to-destination 198.18.34.2
iptables -t nat -I POSTROUTING -p tcp --dport 61001:61021 -o wlan1 -s 198.18.34.2  -j MASQUERADE