min_lat = 9.6150
max_lat = 9.6265
min_lon = 41.8365
max_lon = 41.8470

def to_canvas(lat, lon):
    dx = round((lon - min_lon) / (max_lon - min_lon), 3)
    dy = round(1.0 - (lat - min_lat) / (max_lat - min_lat), 3)
    return dx, dy

print("Wana Gate (9.61965, 41.83705):", to_canvas(9.61965, 41.83705))
print("Toni Gate (9.62290, 41.83789):", to_canvas(9.62290, 41.83789))
print("Mermessa Gate (9.61594, 41.83761):", to_canvas(9.61594, 41.83761))
print("Main Library (9.62143, 41.84258):", to_canvas(9.62143, 41.84258))
print("Tech Faculty (9.62142, 41.84169):", to_canvas(9.62142, 41.84169))
print("Stadium (9.61690, 41.84140):", to_canvas(9.61690, 41.84140))

