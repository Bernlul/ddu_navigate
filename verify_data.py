import json

with open("parsed_osm.json", "r", encoding="utf-8") as f:
    data = json.load(f)

with open("ddu_boundary_coords.json", "r") as f:
    boundary = json.load(f)

print(f"Boundary points: {len(boundary)}")
print(f"Buildings: {len(data['buildings'])}")

