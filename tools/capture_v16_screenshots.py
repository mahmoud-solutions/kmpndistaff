import json
import os
import subprocess
import time

DEVICE = "17EBF80E-E815-4AC4-A418-84940A87F599"
BUNDLE_ID = "com.beelabs.kmpndistaff"
OUTPUT_DIR = "/Users/mahmoudashraf/.gemini/antigravity-ide/brain/74f5cf3b-fe11-4760-a6be-4de096b1fbb9/screenshots"

os.makedirs(OUTPUT_DIR, exist_ok=True)

targets = [
    ("emergency_home", "/emergency/home", False),
    ("emergency_sos", "/emergency/home/sos", False),
    ("emergency_declare", "/emergency/home/declare", False),
    ("emergency_declare_confirm", "/emergency/home/declare", True),
    ("emergency_active", "/emergency/home/active", False),
    ("emergency_cases", "/emergency/cases", False),
]

configs = [
    ("ar_light", False, False),
    ("ar_dark", False, True),
    ("en_light", True, False),
    ("en_dark", True, True),
]

for screen_name, route, show_confirm in targets:
    for config_name, is_en, is_dark in configs:
        filename = f"{screen_name}_{config_name}.png"
        filepath = os.path.join(OUTPUT_DIR, filename)

        cfg = {
            "route": route,
            "isEnglish": is_en,
            "isDark": is_dark,
            "showConfirm": show_confirm,
        }
        with open("/tmp/kmpndi_config.json", "w") as f:
            json.dump(cfg, f)

        target_locale = "en" if is_en else "ar"
        appearance = "dark" if is_dark else "light"

        subprocess.run(["xcrun", "simctl", "terminate", DEVICE, BUNDLE_ID], check=False)
        subprocess.run(
            ["xcrun", "simctl", "spawn", DEVICE, "defaults", "write", BUNDLE_ID, "flutter.locale", "-string", target_locale],
            check=True,
        )
        subprocess.run(["xcrun", "simctl", "ui", DEVICE, "appearance", appearance], check=False)
        subprocess.run(["xcrun", "simctl", "launch", DEVICE, BUNDLE_ID], check=True)
        time.sleep(3.0)
        subprocess.run(["xcrun", "simctl", "io", DEVICE, "screenshot", filepath], check=True)
        print(f"Captured {filename}")

if os.path.exists("/tmp/kmpndi_config.json"):
    os.remove("/tmp/kmpndi_config.json")
print("All 24 v16 screenshots captured successfully.")
