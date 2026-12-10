import json
import os
import subprocess
import time

DEVICE = "17EBF80E-E815-4AC4-A418-84940A87F599"
BUNDLE_ID = "com.beelabs.kmpndistaff"
OUTPUT_DIR = "/Users/mahmoudashraf/.gemini/antigravity-ide/brain/74f5cf3b-fe11-4760-a6be-4de096b1fbb9/screenshots"

os.makedirs(OUTPUT_DIR, exist_ok=True)

targets = [
    # 16 main required screenshots
    ("gate_home", "/gate/home"),
    ("gate_scanner", "/gate/home/scanner"),
    ("gate_inside", "/gate/inside"),
    ("gate_more", "/gate/more"),
]

configs = [
    ("ar_light", False, False),
    ("ar_dark", False, True),
    ("en_light", True, False),
    ("en_dark", True, True),
]

for screen_name, route in targets:
    for config_name, is_en, is_dark in configs:
        filename = f"{screen_name}_{config_name}.png"
        filepath = os.path.join(OUTPUT_DIR, filename)
        
        cfg = {"route": route, "isEnglish": is_en, "isDark": is_dark}
        with open("/tmp/kmpndi_config.json", "w") as f:
            json.dump(cfg, f)
            
        appearance = "dark" if is_dark else "light"
        subprocess.run(["xcrun", "simctl", "ui", DEVICE, "appearance", appearance], check=False)
        subprocess.run(["xcrun", "simctl", "terminate", DEVICE, BUNDLE_ID], check=False)
        subprocess.run(["xcrun", "simctl", "launch", DEVICE, BUNDLE_ID], check=True)
        time.sleep(2.0)
        subprocess.run(["xcrun", "simctl", "io", DEVICE, "screenshot", filepath], check=True)
        print(f"Captured {filename}")

# Extra states
extras = [
    ("gate_home_break_ar.png", "/gate/home?mode=break", False, False),
    ("gate_home_offline_ar.png", "/gate/home?mode=offline", False, False),
    ("gate_expected_ar.png", "/gate/expected", False, False),
    ("gate_shift_log_ar.png", "/gate/log", False, False),
    ("role_picker_ar.png", "/", False, False),
    ("role_picker_en.png", "/", True, False),
    ("design_components_ar.png", "/design-components", False, False),
]

for filename, route, is_en, is_dark in extras:
    filepath = os.path.join(OUTPUT_DIR, filename)
    cfg = {"route": route, "isEnglish": is_en, "isDark": is_dark}
    with open("/tmp/kmpndi_config.json", "w") as f:
        json.dump(cfg, f)
    appearance = "dark" if is_dark else "light"
    subprocess.run(["xcrun", "simctl", "ui", DEVICE, "appearance", appearance], check=False)
    subprocess.run(["xcrun", "simctl", "terminate", DEVICE, BUNDLE_ID], check=False)
    subprocess.run(["xcrun", "simctl", "launch", DEVICE, BUNDLE_ID], check=True)
    time.sleep(2.0)
    subprocess.run(["xcrun", "simctl", "io", DEVICE, "screenshot", filepath], check=True)
    print(f"Captured {filename}")
