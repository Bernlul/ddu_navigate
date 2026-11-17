import json

with open("ddu_boundary_coords.json", "r") as f:
    poly = json.load(f)

def is_point_in_polygon(lat, lon, polygon):
    in_poly = False
    j = len(polygon) - 1
    for i in range(len(polygon)):
        yi, xi = polygon[i]
        yj, xj = polygon[j]
        if ((yi < lat and yj >= lat) or (yj < lat and yi >= lat)) and (xi <= lon or xj <= lon):
            if xi + (lat - yi) / (yj - yi) * (xj - xi) < lon:
                in_poly = not in_poly
        j = i
    return in_poly

test_points = [
    ("Campus Center", 9.62120, 41.84230),
    ("Wana Gate", 9.61965, 41.83715),
    ("Tech Faculty", 9.62102, 41.84152),
    ("Main Library", 9.62182, 41.84275),
    ("Outside 1km West (City)", 9.61900, 41.82500),
    ("Outside 2km North", 9.63500, 41.84200),
    ("Outside 2km South", 9.60500, 41.84200),
]

for name, lat, lon in test_points:
    inside = is_point_in_polygon(lat, lon, poly)
    print(f"{name} ({lat}, {lon}) -> Inside: {inside}")

