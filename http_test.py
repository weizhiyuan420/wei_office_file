import socket
import time
import _thread
i=0
def send_data():
    print("send_data start")
    s1 = socket.socket()
    s1.connect(('192.168.31.20', 52244))
    send_data = "GET / HTTP/1.1\r\n"
    s1.send(send_data.encode())
    print("send_data ing")
    text = s1.recv(128).decode()
    print("send_data end")
    print("response:{text}")
    time.sleep(10)

while i<10000:
    i += 1
    _thread.start_new_thread(send_data,())
    if i<1024:
        time.sleep(0.01)
    else:
        time.sleep(2)
    print("i: ",i)
