import urllib.request
import json
import xml.etree.ElementTree as ET

# Bounding box for DDU campus from way 405068669:
# min_lat: 9.615, min_lon: 41.836, max_lat: 9.627, max_lon: 41.848
bbox = "41.836,9.615,41.848,9.627"
url = f"https://api.openstreetmap.org/api/0.6/map?bbox={bbox}"
headers = {"User-Agent": "DDUNavigateApp/1.0 (test@ddu.edu.et)"}

req = urllib.request.Request(url, headers=headers)
try:
    with urllib.request.urlopen(req, timeout=30) as resp:
        xml_data = resp.read()
        print(f"Downloaded XML bytes: {len(xml_data)}")
        with open("ddu_osm_map.xml", "wb") as f:
            f.write(xml_data)
        print("Saved ddu_osm_map.xml")
except Exception as e:
    print("Error:", e)

