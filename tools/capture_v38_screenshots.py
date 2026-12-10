import json
import os
import subprocess
import time

DEVICE = "17EBF80E-E815-4AC4-A418-84940A87F599"
BUNDLE_ID = "com.beelabs.kmpndistaff"
OUTPUT_DIR = "/Users/mahmoudashraf/.gemini/antigravity-ide/brain/74f5cf3b-fe11-4760-a6be-4de096b1fbb9/screenshots"

os.makedirs(OUTPUT_DIR, exist_ok=True)

def is_booted():
    res = subprocess.run(["xcrun", "simctl", "list", "devices"], capture_output=True, text=True)
    for line in res.stdout.splitlines():
        if DEVICE in line and "(Booted)" in line:
            return True
    return False

def ensure_booted():
    if not is_booted():
        print("Simulator not booted, booting now...")
        subprocess.run(["xcrun", "simctl", "boot", DEVICE], check=False)
        time.sleep(5)

ensure_booted()

container_res = subprocess.run(
    ["xcrun", "simctl", "get_app_container", DEVICE, BUNDLE_ID, "data"],
    capture_output=True,
    text=True,
    check=True,
)
container_data = container_res.stdout.strip()
container_tmp_dir = os.path.join(container_data, "tmp")
os.makedirs(container_tmp_dir, exist_ok=True)
container_config = os.path.join(container_tmp_dir, "kmpndi_config.json")

targets = [
    ("admin_audit", "/admin/more/audit"),
    ("admin_settings", "/admin/settings"),
    ("admin_subscription", "/admin/settings/subscription"),
    ("admin_policy", "/admin/settings/policy"),
]

configs = [
    ("ar_light", False, False),
    ("ar_dark", False, True),
    ("en_light", True, False),
    ("en_dark", True, True),
]

def take_screenshot(filepath):
    for attempt in range(5):
        try:
            subprocess.run(
                ["xcrun", "simctl", "io", DEVICE, "screenshot", filepath],
                capture_output=True,
                text=True,
                check=True,
            )
            return True
        except subprocess.CalledProcessError as e:
            print(f"Retry {attempt + 1}/5 for screenshot {os.path.basename(filepath)}: {e.stderr.strip()}")
            time.sleep(1.5)
    raise RuntimeError(f"Failed to take screenshot for {filepath}")

for screen_name, route in targets:
    for config_name, is_en, is_dark in configs:
        filename = f"{screen_name}_{config_name}.png"
        filepath = os.path.join(OUTPUT_DIR, filename)

        if os.path.exists(filepath) and os.path.getsize(filepath) > 1000:
            print(f"Already captured {filename}, skipping.")
            continue

        ensure_booted()

        cfg = {
            "route": route,
            "isEnglish": is_en,
            "isDark": is_dark,
            "showConfirm": False,
            "showAvailability": False,
            "showCloseConfirm": False,
            "showTransferConfirm": False,
            "showAudience": False,
            "showIssueConfirm": False,
            "showStopConfirm": False,
        }
        with open("/tmp/kmpndi_config.json", "w") as f:
            json.dump(cfg, f)
        with open(container_config, "w") as f:
            json.dump(cfg, f)

        target_locale = "en" if is_en else "ar"
        appearance = "dark" if is_dark else "light"

        subprocess.run(["xcrun", "simctl", "terminate", DEVICE, BUNDLE_ID], check=False)
        time.sleep(0.5)
        subprocess.run(
            ["xcrun", "simctl", "spawn", DEVICE, "defaults", "write", BUNDLE_ID, "flutter.locale", "-string", target_locale],
            check=False,
        )
        subprocess.run(["xcrun", "simctl", "ui", DEVICE, "appearance", appearance], check=False)
        time.sleep(0.5)

        launch_args = [
            "xcrun",
            "simctl",
            "launch",
            DEVICE,
            BUNDLE_ID,
            f"route={route}",
            f"dark={'true' if is_dark else 'false'}",
            f"en={'true' if is_en else 'false'}",
        ]

        subprocess.run(launch_args, check=True)
        time.sleep(2.5)
        take_screenshot(filepath)
        print(f"Captured {filename}")

for path in ["/tmp/kmpndi_config.json", container_config]:
    if os.path.exists(path):
        os.remove(path)
print("All 16 v38 screenshots captured successfully.")
