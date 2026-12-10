import json
import os
import subprocess
import time

DEVICE = "17EBF80E-E815-4AC4-A418-84940A87F599"
BUNDLE_ID = "com.beelabs.kmpndistaff"
OUTPUT_DIR = "/Users/mahmoudashraf/.gemini/antigravity-ide/brain/74f5cf3b-fe11-4760-a6be-4de096b1fbb9/screenshots"

os.makedirs(OUTPUT_DIR, exist_ok=True)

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
    ("residents_rules", "/residents/more/visitor-rules", False),
    ("residents_edit_rule", "/residents/more/visitor-rules/rule/visitors", False),
    ("announcements_home", "/announcements/home", False),
    ("announcements_new", "/announcements/home/new", False),
    ("announcements_audience_sheet", "/announcements/home/new", True),
    ("announcements_list", "/announcements/posts", False),
    ("announcements_more", "/announcements/more", False),
]

configs = [
    ("ar_light", False, False),
    ("ar_dark", False, True),
    ("en_light", True, False),
    ("en_dark", True, True),
]

for screen_name, route, show_audience in targets:
    for config_name, is_en, is_dark in configs:
        filename = f"{screen_name}_{config_name}.png"
        filepath = os.path.join(OUTPUT_DIR, filename)
        if os.path.exists(filepath):
            print(f"Already exists: {filename}")
            continue

        cfg = {
            "route": route,
            "isEnglish": is_en,
            "isDark": is_dark,
            "showConfirm": False,
            "showAvailability": False,
            "showCloseConfirm": False,
            "showTransferConfirm": False,
            "showAudience": show_audience,
        }
        with open("/tmp/kmpndi_config.json", "w") as f:
            json.dump(cfg, f)
        with open(container_config, "w") as f:
            json.dump(cfg, f)

        target_locale = "en" if is_en else "ar"
        appearance = "dark" if is_dark else "light"

        subprocess.run(["xcrun", "simctl", "terminate", DEVICE, BUNDLE_ID], check=False)
        subprocess.run(
            ["xcrun", "simctl", "spawn", DEVICE, "defaults", "write", BUNDLE_ID, "flutter.locale", "-string", target_locale],
            check=True,
        )
        subprocess.run(["xcrun", "simctl", "ui", DEVICE, "appearance", appearance], check=False)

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
        if show_audience:
            launch_args.append("audience=true")

        subprocess.run(launch_args, check=True)
        time.sleep(2.5)
        subprocess.run(["xcrun", "simctl", "io", DEVICE, "screenshot", filepath], check=True)
        print(f"Captured {filename}")

for path in ["/tmp/kmpndi_config.json", container_config]:
    if os.path.exists(path):
        os.remove(path)
print("All 28 v32 screenshots captured successfully.")
