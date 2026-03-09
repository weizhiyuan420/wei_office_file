import socket

# 创建UDP套接字
sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)

# 绑定到指定的IP和端口
sock.bind(('0.0.0.0', 5353))

# 加入多播组
mreq = socket.inet_aton('224.0.0.251') + socket.inet_aton('0.0.0.0')
sock.setsockopt(socket.IPPROTO_IP, socket.IP_ADD_MEMBERSHIP, mreq)

# 接收数据
while True:
    data, addr = sock.recvfrom(1024)
    print('Received data:', data)
    print('From address:', addr)

# 关闭套接字
sock.close()
