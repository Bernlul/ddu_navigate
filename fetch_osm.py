import urllib.request
import urllib.parse
import json

query = """
[out:json][timeout:30];
(
  node(9.610,41.830,9.630,41.860);
  way(9.610,41.830,9.630,41.860);
);
out center tags;
"""

url = "https://overpass-api.de/api/interpreter"
data = urllib.parse.urlencode({"data": query}).encode("utf-8")
req = urllib.request.Request(url, data=data, headers={"User-Agent": "DDUNavigateApp/1.0 (contact@example.com)"})
try:
    with urllib.request.urlopen(req, timeout=30) as resp:
        content = json.loads(resp.read().decode('utf-8'))
        print(f"Total elements: {len(content.get('elements', []))}")
        with open("osm_data.json", "w", encoding="utf-8") as f:
            json.dump(content, f, indent=2, ensure_ascii=False)
        print("Saved to osm_data.json successfully")
except Exception as e:
    print("Error:", e)
