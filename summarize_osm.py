import json

with open('parsed_osm.json', 'r', encoding='utf-8') as f:
    d = json.load(f)

with open('osm_summary.txt', 'w', encoding='utf-8') as out:
    out.write("GATES:\n")
    for g in d['gates']:
        out.write(f"ID:{g['id']} Lat:{g['lat']:.6f} Lon:{g['lon']:.6f} Tags:{g['tags']}\n")
    
    out.write("\nBUILDINGS:\n")
    for b in d['buildings']:
        name = b.get('name') or '(unnamed)'
        bldg_type = b['tags'].get('building', 'unknown')
        amenity = b['tags'].get('amenity', 'none')
        leisure = b['tags'].get('leisure', 'none')
        center = b['center']
        out.write(f"ID:{b['id']} Name:{name} Bldg:{bldg_type} Amenity:{amenity} Leisure:{leisure} Center:[{center[0]:.6f}, {center[1]:.6f}]\n")

print("Summary written to osm_summary.txt")

