# Task 10 stand-ins. "pumps": 10 constrained IoT emulators (single-threaded, tiny backlog, slow, like weak firmware).
import sys, time, socket, threading
def pump(ip, pid):
    s=socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR,1); s.bind((ip,80)); s.listen(2)
    while True:
        c,a=s.accept(); c.settimeout(3)
        try:
            req=c.recv(1024)          # one client at a time: a half-open or slow request blocks the device
            time.sleep(0.15)
            if req:
                body=f"InfusionPump IP-{pid:02d} fw=1.0.3 status=RUNNING rate=50ml/h".encode()
                c.sendall(b"HTTP/1.0 200 OK\r\nServer: PumpOS/1.0\r\nContent-Length: %d\r\n\r\n"%len(body)+body)
        except Exception: pass
        c.close()
for i in range(10): threading.Thread(target=pump,args=(f"10.10.30.{101+i}",i+1),daemon=True).start()
while True: time.sleep(60)
