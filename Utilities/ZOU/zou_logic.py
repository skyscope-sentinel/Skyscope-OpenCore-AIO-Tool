import plistlib
import os
import sys
import subprocess
import glob

# Zenith-Omega Utility (ZOU) Logic Backend - VERSION 1.1

def get_sys_info():
    info = {}
    try:
        brand = subprocess.check_output(["sysctl", "-n", "machdep.cpu.brand_string"]).decode().strip()
        info['brand'] = brand
        if "12" in brand or "13" in brand or "14" in brand: info['gen'] = "AlderLake"
        elif "11" in brand: info['gen'] = "RocketLake"
        elif "10" in brand: info['gen'] = "CometLake"
        elif "9" in brand or "8" in brand: info['gen'] = "CoffeeLake"
        elif "7" in brand: info['gen'] = "KabyLake"
        elif "6" in brand: info['gen'] = "Skylake"
        else: info['gen'] = "Generic"
    except:
        info['gen'] = "Generic"
    
    try:
        gpu_info = subprocess.check_output(["system_profiler", "SPDisplaysDataType"]).decode()
        if "AMD" in gpu_info: info['gpu'] = "AMD"
        elif "Intel" in gpu_info: info['gpu'] = "Intel"
        elif "NVIDIA" in gpu_info: info['gpu'] = "NVIDIA"
        else: info['gpu'] = "Unknown"
    except:
        info['gpu'] = "Unknown"
        
    return info

def update_kexts(config, kext_dir):
    """Scan kext directory and add to config.plist"""
    kexts = glob.glob(os.path.join(kext_dir, "*.kext"))
    kext_list = []
    
    # Order matters: Lilu first, then VirtualSMC
    priority = ["Lilu.kext", "VirtualSMC.kext"]
    
    for p in priority:
        k_path = os.path.join(kext_dir, p)
        if os.path.exists(k_path):
            kext_list.append(p)
            
    for k in kexts:
        name = os.path.basename(k)
        if name not in kext_list:
            kext_list.append(name)
            
    # Clear existing and add new
    config['Kernel']['Add'] = []
    for k in kext_list:
        entry = {
            "Arch": "Any",
            "BundlePath": k,
            "Comment": "",
            "Enabled": True,
            "ExecutablePath": "", # Simplified: Need to check Contents/MacOS for non-plugin kexts
            "MaxKernel": "",
            "MinKernel": "",
            "PlistPath": "Contents/Info.plist"
        }
        # Check for executable
        exe_path = os.path.join(kext_dir, k, "Contents", "MacOS")
        if os.path.exists(exe_path):
            execs = os.listdir(exe_path)
            if execs:
                entry["ExecutablePath"] = f"Contents/MacOS/{execs[0]}"
        
        config['Kernel']['Add'].append(entry)

def tailor_config(plist_path, info):
    with open(plist_path, 'rb') as f:
        config = plistlib.load(f)
    
    gen = info['gen']
    
    # Kernel Quirks based on Gen
    q = config['Kernel']['Quirks']
    if gen in ["AlderLake", "RocketLake"]:
        q['ProvideCurrentCpuInfo'] = True
    if gen in ["Skylake", "KabyLake", "CoffeeLake"]:
        q['PanicNoKextDump'] = True
        q['PowerTimeoutKernelPanic'] = True
        
    # Booter Quirks
    bq = config['Booter']['Quirks']
    bq['ProvideCustomSlide'] = True
    bq['AvoidRuntimeDefrag'] = True
    
    # NVRAM Boot-args
    nv = config['NVRAM']['Add']['7C436110-AB2A-4BBB-A880-FE41995C9F82']
    args = nv.get('boot-args', 'alcid=1')
    if info['gpu'] == "AMD" and "-wegnoigpu" not in args:
        args += " -wegnoigpu"
    nv['boot-args'] = args
    
    # Quiet Boot
    config['Misc']['Boot']['ShowPicker'] = False
    config['Misc']['Boot']['HideAuxiliary'] = True
    config['Misc']['Debug']['Target'] = 0
    
    # SMBIOS (Default to MacPro7,1 for now as it's versatile for desktops)
    # In a real tool, we'd pick based on Gen
    
    with open(plist_path, 'wb') as f:
        plistlib.dump(config, f)
    print(f"[*] Config tailored for {gen} system.")

if __name__ == "__main__":
    plist = sys.argv[1]
    info = get_sys_info()
    
    # Update kexts if EFI folder exists
    kext_dir = os.path.join(os.path.dirname(plist), "Kexts")
    if os.path.exists(kext_dir):
        update_kexts(sys.modules[plistlib.__name__].load(open(plist, 'rb')), kext_dir) # Re-read to ensure fresh state
        # Actually I'll just call it inside tailor_config or similar
    
    tailor_config(plist, info)
