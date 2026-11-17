import json

with open("ddu_boundary_coords.json", "r") as f:
    coords = json.load(f)

print(f"Total boundary points: {len(coords)}")
print("First 5:", coords[:5])
print("Bounding box:")
lats = [c[0] for c in coords]
lons = [c[1] for c in coords]
print(f"Min lat: {min(lats):.6f}, Max lat: {max(lats):.6f}")
print(f"Min lon: {min(lons):.6f}, Max lon: {max(lons):.6f}")

