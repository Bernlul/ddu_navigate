import json

with open("parsed_osm.json", "r", encoding="utf-8") as f:
    data = json.load(f)

bldgs = data['buildings']
bldgs.sort(key=lambda b: (b['center'][1], b['center'][0]))

with open("bldgs_list.txt", "w", encoding="utf-8") as out:
    out.write(f"Total OSM buildings: {len(bldgs)}\n")
    for idx, b in enumerate(bldgs):
        lat, lon = b['center']
        tags = b['tags']
        osm_id = b['id']
        name = tags.get('name', tags.get('name:en', ''))
        amenity = tags.get('amenity', '')
        leisure = tags.get('leisure', '')
        bldg = tags.get('building', '')
        out.write(f"#{idx+1:02d} ID:{osm_id} at ({lat:.6f}, {lon:.6f}) - name:'{name}' bldg:'{bldg}' amenity:'{amenity}' leisure:'{leisure}' poly_pts:{len(b['polygon'])}\n")

print("Done. Wrote bldgs_list.txt")
