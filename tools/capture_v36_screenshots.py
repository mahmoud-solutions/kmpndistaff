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
    ("admin_overview", "/admin/overview", False),
    ("admin_staff", "/admin/staff", False),
    ("admin_add_staff", "/admin/staff/add", False),
    ("admin_add_staff_role", "/admin/staff/add/role", False),
    ("admin_staff_profile", "/admin/staff/member/mahmoud-fathy", False),
    ("admin_stop_confirm", "/admin/staff/member/mahmoud-fathy", True),
    ("finance_more", "/finance/more", False),
]

configs = [
    ("ar_light", False, False),
    ("ar_dark", False, True),
    ("en_light", True, False),
    ("en_dark", True, True),
]

for screen_name, route, show_stop_confirm in targets:
    for config_name, is_en, is_dark in configs:
        filename = f"{screen_name}_{config_name}.png"
        filepath = os.path.join(OUTPUT_DIR, filename)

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
            "showStopConfirm": show_stop_confirm,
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
        if show_stop_confirm:
            launch_args.append("stopConfirm=true")

        subprocess.run(launch_args, check=True)
        time.sleep(2.5)
        subprocess.run(["xcrun", "simctl", "io", DEVICE, "screenshot", filepath], check=True)
        print(f"Captured {filename}")

for path in ["/tmp/kmpndi_config.json", container_config]:
    if os.path.exists(path):
        os.remove(path)
print("All 28 v36 screenshots captured successfully.")
