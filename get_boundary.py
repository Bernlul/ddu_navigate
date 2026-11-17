import xml.etree.ElementTree as ET
import json

tree = ET.parse("ddu_osm_map.xml")
root = tree.getroot()

nodes = {}
for n in root.findall("node"):
    nid = n.attrib["id"]
    lat = float(n.attrib["lat"])
    lon = float(n.attrib["lon"])
    nodes[nid] = (lat, lon)

for w in root.findall("way"):
    if w.attrib["id"] == "405068669":
        nd_refs = [nd.attrib["ref"] for nd in w.findall("nd")]
        coords = [nodes[ref] for ref in nd_refs if ref in nodes]
        print(f"Way 405068669 has {len(coords)} boundary points.")
        with open("ddu_boundary_coords.json", "w") as f:
            json.dump(coords, f)
        break

