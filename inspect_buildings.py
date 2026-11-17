import json

with open("parsed_osm.json", "r", encoding="utf-8") as f:
    data = json.load(f)

print(f"Total buildings: {len(data['buildings'])}")
for b in data["buildings"]:
    poly = b["polygon"]
    min_lat = min(p[0] for p in poly)
    max_lat = max(p[0] for p in poly)
    min_lon = min(p[1] for p in poly)
    max_lon = max(p[1] for p in poly)
    center = b["center"]
    tags = b["tags"]
    print(f"ID:{b['id']} Center:({center[0]:.6f}, {center[1]:.6f}) Size:({(max_lat-min_lat)*111000:.1f}m x {(max_lon-min_lon)*111000*0.98:.1f}m) Tags:{tags}")

