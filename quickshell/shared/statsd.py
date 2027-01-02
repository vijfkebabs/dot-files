#!/usr/bin/env python3
"""Single shared stats poller for the Quickshell configs."""
import fcntl
import glob
import json
import os
import shutil
import subprocess
import sys
import time

RUNTIME = os.environ.get("XDG_RUNTIME_DIR") or "/tmp"
BASE = os.path.join(RUNTIME, "quickshell")
STATE = os.path.join(BASE, "stats.json")
REFRESH = os.path.join(BASE, "stats.refresh")
LOCK = os.path.join(BASE, "stats.lock")
INTERVAL = 4.0


def read_file(path):
    try:
        with open(path) as f:
            return f.read().strip()
    except OSError:
        return ""


def poll_cpu():
    try:
        out = subprocess.check_output(
            ["sh", "-c", "LC_ALL=C top -bn1 | awk '/Cpu\\(s\\)/ {for (i=1;i<=NF;i++) if ($i==\"id,\") {printf \"%d\\n\", 100-$(i-1); exit}}'"],
            text=True, stderr=subprocess.DEVNULL, timeout=5)
        return int(out.strip()) if out.strip().isdigit() else 0
    except Exception:
        return 0


def poll_temp():
    try:
        out = subprocess.check_output(["sensors"], text=True, stderr=subprocess.DEVNULL, timeout=5)
    except Exception:
        return None
    for line in out.splitlines():
        if "Package id 0:" in line:
            raw = line.split("Package id 0:", 1)[1].strip().split()[0]
            raw = raw.lstrip("+")
            digits = "".join(ch for ch in raw if ch.isdigit() or ch == ".")
            try:
                return int(float(digits) + 0.5)
            except ValueError:
                return None
    return None


def poll_gpu():
    # Never touch a suspended NVIDIA GPU (runtime_status) and never call
    # nvidia-smi unless sysfs confirms the GPU is not suspended.
    statuses = glob.glob("/sys/bus/pci/drivers/nvidia/*/power/runtime_status")
    if statuses:
        status = read_file(statuses[0]).lower()
        if not status or status in ("suspended", "suspending"):
            return "n/a", "n/a"
        try:
            out = subprocess.check_output(
                ["nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu",
                 "--format=csv,noheader,nounits"],
                text=True, stderr=subprocess.DEVNULL, timeout=3)
            line = out.strip().splitlines()[0]
            u, t = [p.strip() for p in line.split(",", 1)]
            if u.isdigit() and t.isdigit():
                return f"{u}%", str(int(t) * 1000)
            return "n/a", "n/a"
        except Exception:
            return "n/a", "n/a"

    # Intel/AMD sysfs rc6 fallback
    files = (glob.glob("/sys/class/drm/card*/gt/gt0/rc6_residency_ms")
             + glob.glob("/sys/class/drm/card*/power/rc6_residency_ms"))
    for path in files[:1]:
        try:
            a = int(read_file(path))
            t0 = int(time.time() * 1000)
            time.sleep(0.5)
            b = int(read_file(path))
            t1 = int(time.time() * 1000)
            elapsed = max(1, t1 - t0)
            pct = 100 - (b - a) * 100 // elapsed
            pct = max(0, min(100, pct))
            return f"{pct}%", "n/a"
        except Exception:
            return "n/a", "n/a"
    return "n/a", "n/a"


def poll_mem():
    total = 0
    available = 0
    try:
        with open("/proc/meminfo") as f:
            for line in f:
                if line.startswith("MemTotal:"):
                    total = int(line.split()[1])
                elif line.startswith("MemAvailable:"):
                    available = int(line.split()[1])
    except OSError:
        pass
    return (total - available) / 1048576.0, (total / 1048576.0) if total else 1.0


def poll_disk():
    try:
        usage = shutil.disk_usage("/")
        used = usage.used / 1073741824.0
        total = usage.total / 1073741824.0
        return used, total, True
    except OSError:
        return 0.0, 0.0, False


def poll_battery():
    capacities = sorted(glob.glob("/sys/class/power_supply/BAT*/capacity"))
    statuses = sorted(glob.glob("/sys/class/power_supply/BAT*/status"))
    if not capacities:
        return 100, False, "Full"
    cap_text = read_file(capacities[0])
    try:
        percent = int(cap_text)
    except ValueError:
        percent = 100
    status = read_file(statuses[0]) if statuses else "Full"
    if not status:
        status = "Full"
    charging = status in ("Charging", "Not charging")
    return percent, charging, status


def collect():
    cpu = poll_cpu()
    temp = poll_temp()
    gpu_str, gpu_temp_raw = poll_gpu()
    mem_used, mem_total = poll_mem()
    disk_used, disk_total, disk_ok = poll_disk()
    if disk_ok:
        disk_used = round(disk_used, 1)
        disk_total = round(disk_total, 1)
    battery, charging, battery_status = poll_battery()

    gpu_usage = 0
    if gpu_str != "n/a" and gpu_str.rstrip("%").isdigit():
        gpu_usage = int(gpu_str.rstrip("%"))

    temp_str = f"{temp}°C" if temp is not None else "n/a"
    if gpu_temp_raw != "n/a":
        gpu_temp_str = f"{int(gpu_temp_raw) / 1000:.0f}°C"
    elif gpu_str != "n/a":
        gpu_temp_str = temp_str
    else:
        gpu_temp_str = "n/a"

    return {
        "cpu": cpu,
        "tempStr": temp_str,
        "gpuStr": gpu_str,
        "gpuUsage": gpu_usage,
        "gpuTempStr": gpu_temp_str,
        "memUsed": round(mem_used, 1),
        "memTotal": round(mem_total, 1),
        "ram": f"{mem_used:.1f}",
        "diskUsed": disk_used,
        "diskTotal": disk_total if disk_ok else 1.0,
        "diskUsedStr": f"{disk_used:.1f}" if disk_ok else "n/a",
        "diskTotalStr": f"{disk_total:.1f}" if disk_ok else "n/a",
        "diskAvailable": disk_ok,
        "battery": battery,
        "charging": charging,
        "batteryStatus": battery_status,
        "updatedAt": int(time.time() * 1000),
    }


def write_state(data):
    try:
        with open(STATE, "w") as f:
            json.dump(data, f)
    except OSError:
        pass


def default_state():
    return {
        "cpu": 8,
        "tempStr": "50°C",
        "gpuStr": "n/a",
        "gpuUsage": 0,
        "gpuTempStr": "n/a",
        "memUsed": 7.9,
        "memTotal": 30.8,
        "ram": "7.9",
        "diskUsed": 142,
        "diskTotal": 235,
        "diskUsedStr": "142.0",
        "diskTotalStr": "235.0",
        "diskAvailable": True,
        "battery": 100,
        "charging": False,
        "batteryStatus": "Full",
        "updatedAt": int(time.time() * 1000),
    }


def main():
    if "--once" in sys.argv:
        print(json.dumps(collect()))
        return

    os.makedirs(BASE, exist_ok=True)
    lock_file = open(LOCK, "w")
    try:
        fcntl.flock(lock_file, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        return

    write_state(default_state())
    last_refresh = 0.0
    next_poll = 0.0
    while True:
        now = time.time()
        refresh = False
        try:
            mtime = os.stat(REFRESH).st_mtime
            if mtime != last_refresh:
                last_refresh = mtime
                refresh = True
        except OSError:
            pass
        if now >= next_poll or refresh:
            write_state(collect())
            next_poll = time.time() + INTERVAL
        time.sleep(0.1)


if __name__ == "__main__":
    main()
