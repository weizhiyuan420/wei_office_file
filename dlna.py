import requests
import urllib.parse
import time
i=1
while i<20000:
    url='http://192.168.251.102:61018/description.xml'
    res=requests.get(url) #返回一个消息实体
    print(res)
    #响应头 响应报文（html/xml/json）， 响应状态码
    print("响应头: ",res.headers)
    print("响应状态码: ",res.status_code)
    print("相应正文： ",res.text)

    print("i= ",i)
    i +=1
    time.sleep(0.005)
