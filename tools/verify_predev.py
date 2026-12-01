import os
import re
import json
import subprocess
import tempfile
import xml.etree.ElementTree as ET
import soundfile as sf

ROOT = r"e:\Project\Da Vinci Sense"
ASSETS = os.path.join(ROOT, "assets")
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"

def update_gallery():
    gallery_path = os.path.join(ASSETS, "asset_gallery.html")
    with open(gallery_path, "r", encoding="utf-8") as f:
        html = f.read()

    for i in range(1, 9):
        html = re.sub(rf"(phrase_0{i}_[a-z_]+)\.wav", r"\1.ogg", html)

    html = html.replace("14 UI Icons &amp; Ornaments", "18 UI Icons &amp; Ornaments")
    html = html.replace("<h2>2. UI Icons &amp; Manuscript Ornaments (14)</h2>", "<h2>2. UI Icons &amp; Manuscript Ornaments (18)</h2>")
    html = html.replace("Idle · 8 modular phrases", "Idle · 8 Renaissance Curious BGM (~3m each, .ogg)")

    if "ui_seal_socket_empty" not in html:
        ui_dir = os.path.join(ASSETS, "ui")
        new_cards = []
        for name in ["ui_seal_socket_empty", "ui_coming_soon", "ui_daily_sun", "ui_trial_laurel"]:
            with open(os.path.join(ui_dir, f"{name}.svg"), "r", encoding="utf-8") as sf_in:
                svg_code = sf_in.read().strip()
            new_cards.append(f'<div class="card"><div class="svg-box-sm">{svg_code}</div><div class="code">{name}</div></div>')
        anchor = '</div><div class="code">ui_lock</div></div>'
        if anchor in html:
            html = html.replace(anchor, anchor + "\n" + "\n".join(new_cards), 1)

    with open(gallery_path, "w", encoding="utf-8") as f:
        f.write(html)
    print("Gallery updated.")

def export_store_pngs():
    if not os.path.exists(EDGE):
        print("Edge not found, skipping PNG export.")
        return
    branding_dir = os.path.join(ASSETS, "branding")
    exports = [
        ("app_icon.svg", "app_icon_512.png", 512, 512, "#F7F4EC"),
        ("app_icon_adaptive_fg.svg", "app_icon_adaptive_fg_432.png", 432, 432, "transparent"),
        ("feature_graphic_1024x500.svg", "feature_graphic_1024x500.png", 1024, 500, "#F7F4EC"),
    ]
    with tempfile.TemporaryDirectory() as tmp:
        for svg_name, png_name, w, h, bg in exports:
            svg_path = os.path.join(branding_dir, svg_name)
            with open(svg_path, "r", encoding="utf-8") as f:
                svg_txt = f.read()
            html_file = os.path.join(tmp, f"{png_name}.html")
            with open(html_file, "w", encoding="utf-8") as f:
                f.write(
                    f"<!doctype html><html><body style='margin:0;padding:0;background:{bg};overflow:hidden;'>"
                    f"<div style='width:{w}px;height:{h}px;'>{svg_txt}</div></body></html>"
                )
            out_png = os.path.join(branding_dir, png_name)
            url = "file:///" + html_file.replace("\\", "/")
            cmd = [
                EDGE, "--headless", "--disable-gpu", "--no-sandbox",
                f"--window-size={w},{h}",
                f"--screenshot={out_png}",
                url,
            ]
            subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)
            if os.path.exists(out_png):
                print(f"Exported {png_name} ({os.path.getsize(out_png)//1024} KB)")
            else:
                print(f"WARN: Could not export {png_name}")

def verify_all():
    # 1. SVGs
    svg_count = 0
    xml_errors = []
    emoji_hits = []
    emoji_re = re.compile(r"[\U0001F300-\U0001FAFF\u2600-\u27BF]")
    for root, _, files in os.walk(ASSETS):
        for fn in files:
            if fn.endswith(".svg"):
                svg_count += 1
                p = os.path.join(root, fn)
                try:
                    ET.parse(p)
                except Exception as e:
                    xml_errors.append((p, str(e)))
                with open(p, "r", encoding="utf-8") as f:
                    if emoji_re.search(f.read()):
                        emoji_hits.append(p)

    # 2. Audio (14 WAV SFX + 8 OGG BGM)
    audio_count = 0
    audio_errors = []
    for root, _, files in os.walk(os.path.join(ASSETS, "audio")):
        for fn in files:
            if fn.endswith(".wav") or fn.endswith(".ogg"):
                audio_count += 1
                p = os.path.join(root, fn)
                try:
                    info = sf.info(p)
                    if info.frames <= 0:
                        audio_errors.append((p, "0 frames"))
                except Exception as e:
                    audio_errors.append((p, str(e)))

    # 3. Gallery checks
    gallery_path = os.path.join(ASSETS, "asset_gallery.html")
    with open(gallery_path, "r", encoding="utf-8") as f:
        g_html = f.read()
    srcs = re.findall(r'src="([^"]+)"', g_html)
    missing_srcs = [s for s in srcs if not os.path.exists(os.path.join(ASSETS, s))]
    svg_open = len(re.findall(r"<svg\b", g_html))
    svg_close = len(re.findall(r"</svg>", g_html))
    ids = re.findall(r'<(?:linearGradient|radialGradient|filter)\b[^>]*\bid="([^"]+)"', g_html)
    dup_ids = {k: ids.count(k) for k in set(ids) if ids.count(k) > 1}

    # 4. JSON files in assets/puzzles
    json_count = 0
    json_errors = []
    for root, _, files in os.walk(os.path.join(ASSETS, "puzzles")):
        for fn in files:
            if fn.endswith(".json"):
                json_count += 1
                p = os.path.join(root, fn)
                try:
                    with open(p, "r", encoding="utf-8") as f:
                        json.load(f)
                except Exception as e:
                    json_errors.append((p, str(e)))

    print(f"SVGs checked: {svg_count}, XML errors: {len(xml_errors)}, Emoji hits: {len(emoji_hits)}")
    print(f"Audio checked: {audio_count}, errors: {len(audio_errors)}")
    print(f"Gallery Media srcs: {len(srcs)}, missing: {missing_srcs}")
    print(f"Gallery <svg count: {svg_open}, </svg> count: {svg_close}, Duplicate IDs: {dup_ids}")
    print(f"Puzzle/Registry JSON checked: {json_count}, errors: {len(json_errors)}")

    if xml_errors or emoji_hits or audio_errors or missing_srcs or svg_open != svg_close or dup_ids or json_errors:
        raise SystemExit(1)

if __name__ == "__main__":
    update_gallery()
    export_store_pngs()
    verify_all()
