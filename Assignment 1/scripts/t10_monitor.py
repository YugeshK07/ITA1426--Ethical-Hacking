# Clinical "heartbeat": poll every pump once a second and record latency / missed beats.
import socket, time, sys, concurrent.futures as cf
def beat(i):
    t=time.time()
    try:
        c=socket.create_connection((f"10.10.30.{101+i}",80),timeout=1); c.sendall(b"GET /status HTTP/1.0\r\n\r\n"); ok=b"RUNNING" in c.recv(512); c.close()
    except Exception: ok=False
    return ok,(time.time()-t)*1000
end=time.time()+float(sys.argv[1]); n=miss=0; lat=[]
with cf.ThreadPoolExecutor(10) as ex:
    while time.time()<end:
        for ok,ms in ex.map(beat,range(10)):
            n+=1; miss+=not ok; lat.append(ms)
        time.sleep(1)
lat.sort(); print(f"beats={n} missed={miss} ({100*miss/n:.1f}%) median_ms={lat[len(lat)//2]:.0f} p95_ms={lat[int(len(lat)*.95)]:.0f} max_ms={lat[-1]:.0f}")
