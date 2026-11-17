import xml.etree.ElementTree as ET
import json

tree = ET.parse("ddu_osm_map.xml")
root = tree.getroot()

nodes = {}
for n in root.findall("node"):
    nid = n.attrib["id"]
    lat = float(n.attrib["lat"])
    lon = float(n.attrib["lon"])
    tags = {tag.attrib["k"]: tag.attrib["v"] for tag in n.findall("tag")}
    nodes[nid] = {"lat": lat, "lon": lon, "tags": tags}

ways = []
for w in root.findall("way"):
    wid = w.attrib["id"]
    tags = {tag.attrib["k"]: tag.attrib["v"] for tag in w.findall("tag")}
    nd_refs = [nd.attrib["ref"] for nd in w.findall("nd")]
    ways.append({"id": wid, "tags": tags, "nodes": nd_refs})

gates = []
for nid, n in nodes.items():
    if "barrier" in n["tags"] and n["tags"]["barrier"] in ("gate", "entrance") or "entrance" in n["tags"]:
        gates.append({"type": "node", "id": nid, "lat": n["lat"], "lon": n["lon"], "tags": n["tags"]})

buildings = []
for w in ways:
    tags = w["tags"]
    if "building" in tags or "amenity" in tags or "leisure" in tags:
        lats = [nodes[ref]["lat"] for ref in w["nodes"] if ref in nodes]
        lons = [nodes[ref]["lon"] for ref in w["nodes"] if ref in nodes]
        if lats and lons:
            clat = sum(lats) / len(lats)
            clon = sum(lons) / len(lons)
            poly = [[nodes[ref]["lat"], nodes[ref]["lon"]] for ref in w["nodes"] if ref in nodes]
            buildings.append({
                "id": w["id"],
                "name": tags.get("name", tags.get("name:en", "")),
                "tags": tags,
                "center": [clat, clon],
                "polygon": poly
            })

# Save to parsed_osm.json
result = {
    "gates": gates,
    "buildings": buildings
}

with open("parsed_osm.json", "w", encoding="utf-8") as f:
    json.dump(result, f, indent=2, ensure_ascii=False)

print(f"Parsed {len(gates)} gates, {len(buildings)} buildings. Saved to parsed_osm.json")
