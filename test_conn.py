import socket
import time
import _thread
i=0
def send_data():
                print("send_data start")
                s1 = socket.socket()
                s1.connect(('192.168.31.133', 52266))
                while 1:
                                send_data = "GET /index.html HTTP/1.1\r\n"
                                s1.send(send_data.encode())
                                print("send_data end")
                                time.sleep(10)

while i<200000:
        i += 1
        _thread.start_new_thread(send_data,())

        if i<1024:
                time.sleep(0.02)
        else:
                time.sleep(2)
        print("i: ",i)
