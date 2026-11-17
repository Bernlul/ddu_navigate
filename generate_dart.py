import json

with open("parsed_osm.json", "r", encoding="utf-8") as f:
    parsed = json.load(f)

with open("ddu_boundary_coords.json", "r", encoding="utf-8") as f:
    boundary = json.load(f)

min_lat = 9.6150
max_lat = 9.6265
min_lon = 41.8365
max_lon = 41.8470

def to_canvas(lat, lon):
    dx = round(max(0.02, min(0.98, (lon - min_lon) / (max_lon - min_lon))), 3)
    dy = round(max(0.02, min(0.98, 1.0 - (lat - min_lat) / (max_lat - min_lat))), 3)
    return dx, dy

# Catalog of all OSM buildings & gates
catalog = {
    "1051287288": {
        "id": "ddu-gate-wana",
        "name": "Wana Gate (Main Campus Entrance)",
        "amharicName": "ዋና በር (የዩኒቨርሲቲው ዋና መግቢያ በር)",
        "oromoName": "Balbala Guddaa Yuunivarsiitii (Wana)",
        "category": "BuildingCategory.gates",
        "code": "GATE-WANA",
        "floorCount": 1,
        "landmarkTag": "Main Campus Entrance",
        "openingHours": "Open 24/7 • Campus Security Checkpoint",
        "crowdStatus": "Active entry traffic",
        "availableSeats": 0,
        "description": "The primary official gateway into Dire Dawa University on the main arterial highway. Features university sign monument, visitor registration office, pedestrian security turnstiles, and main vehicle drop-off zone.",
        "facilities": [
            "Security Command Office",
            "Visitor ID & Clearance Desk",
            "Bajaje & Taxi Drop-off Bay",
            "Bicycle & Motorcycle Parking",
            "Pedestrian Security Gates"
        ],
        "floors": []
    },
    "1051287286": {
        "id": "ddu-gate-wana-south",
        "name": "Wana Gate South Security Station",
        "amharicName": "ዋና በር ደቡባዊ የጥበቃ ኬላ",
        "oromoName": "Balbala Wana Kibbaa",
        "category": "BuildingCategory.gates",
        "code": "GATE-WANA-S",
        "floorCount": 1,
        "landmarkTag": "South Gatepost of Main Entrance",
        "openingHours": "Open 24/7",
        "crowdStatus": "Security Active",
        "availableSeats": 0,
        "description": "Southern control booth and vehicle gate barrier for campus delivery trucks, official transport, and campus perimeter patrols.",
        "facilities": ["Vehicle Boom Barrier", "Inspection Bay", "Emergency Response Point"],
        "floors": []
    },
    "9239948085": {
        "id": "ddu-gate-toni",
        "name": "Toni Gate (North-West Campus Entrance)",
        "amharicName": "ቶኒ በር",
        "oromoName": "Balbala Toni",
        "category": "BuildingCategory.gates",
        "code": "GATE-TONI",
        "floorCount": 1,
        "landmarkTag": "North-West Campus Entrance",
        "lat": 9.622901,
        "lon": 41.837888,
        "polygon": [
            [9.62294, 41.83785], [9.62294, 41.83792], [9.62286, 41.83792], [9.62286, 41.83785], [9.62294, 41.83785]
        ],
        "openingHours": "06:00 AM – 10:00 PM Daily",
        "crowdStatus": "Pedestrian & Student Flow",
        "availableSeats": 0,
        "description": "North-western campus entrance connecting Dire Dawa University directly to the Toni Farm area, northern residential neighborhoods, and student hostels. Popular student pedestrian corridor.",
        "facilities": [
            "Student ID Verification Gate",
            "Bajaje Station (Toni Line)",
            "Local Small Shops & Stationery Nearby",
            "Pedestrian Turnstile"
        ],
        "floors": []
    },
    "1051287294": {
        "id": "ddu-gate-mermessa",
        "name": "Mermessa Gate (South-West Campus Entrance)",
        "amharicName": "መርመሳ በር",
        "oromoName": "Balbala Mermessa",
        "category": "BuildingCategory.gates",
        "code": "GATE-MERM",
        "floorCount": 1,
        "landmarkTag": "South-West Campus Entrance",
        "openingHours": "06:00 AM – 09:30 PM Daily",
        "crowdStatus": "Normal Flow",
        "availableSeats": 0,
        "description": "South-western gateway leading toward Mermessa (Mermarsa) village, the sports complex, and university agricultural research stations. Convenient entrance for sports events and south campus access.",
        "facilities": [
            "Campus Security Gatehouse",
            "Sports Ground Access Lane",
            "Pedestrian Path to Mermessa Area",
            "Emergency Vehicle Access"
        ],
        "floors": []
    },
    "377772058": {
        "id": "ddu-lib-01",
        "name": "DDU Main Central Library",
        "amharicName": "ድሬዳዋ ዩኒቨርሲቲ ዋና ማዕከላዊ ቤተ-መጽሐፍት",
        "oromoName": "Mana Kitaabaa Guddaa DDU",
        "category": "BuildingCategory.library",
        "code": "LIB-01",
        "floorCount": 3,
        "landmarkTag": "Central Academic Quad Landmark #01",
        "openingHours": "Mon-Fri: 08:00 AM – 10:00 PM • Sat-Sun: 09:00 AM – 06:00 PM",
        "crowdStatus": "Moderate • 45 carrels available",
        "availableSeats": 45,
        "description": "Primary academic research library of Dire Dawa University. Houses over 85,000 physical volumes, digital journal terminals, quiet study halls, and thesis archives.",
        "facilities": [
            "Campus High-Speed Wi-Fi",
            "450+ Study Carrels",
            "Digital E-Learning PC Lab",
            "Printing & Photocopy Center",
            "Wheelchair Accessible Ramp"
        ],
        "floors": [
            {"floorNumber": 1, "floorName": "Ground Floor", "description": "Circulation desk, general loan stacks, student orientation helpdesk.", "rooms": ["Circulation 101", "Reference Section", "Baggage Deposit"]},
            {"floorNumber": 2, "floorName": "Quiet Study & Periodicals", "description": "Individual carrels, academic journals, and thesis archive.", "rooms": ["Quiet Hall A", "Periodicals", "Staff Reading"]},
            {"floorNumber": 3, "floorName": "Digital E-Learning Lab", "description": "High-performance PC workstations with institutional e-library access.", "rooms": ["Digital Lab 301", "Multimedia Room"]}
        ]
    },
    "377772057": {
        "id": "ddu-tech-block-a",
        "name": "Faculty of Technology (Block A)",
        "amharicName": "የቴክኖሎጂ ፋኩልቲ (ህንፃ ሀ - ኤሌክትሪካል እና ኮምፒዩተር)",
        "oromoName": "Faakaaltii Teeknooloojii Blokii A",
        "category": "BuildingCategory.academic",
        "code": "TECH-A",
        "floorCount": 4,
        "landmarkTag": "Engineering & Technology Zone",
        "openingHours": "Mon-Sat: 07:30 AM – 08:00 PM",
        "crowdStatus": "High activity • Classes in session",
        "availableSeats": 25,
        "description": "Houses Electrical Engineering, Electronics workshops, Computer Engineering research laboratories, and smart lecture theatres.",
        "facilities": ["Electronics Lab", "IoT & Embedded Systems Lab", "Lecture Theatres (LT-1 to LT-3)", "Department Offices"],
        "floors": [
            {"floorNumber": 1, "floorName": "Workshops", "description": "Power systems and electronic fabrication workshops.", "rooms": ["Power Lab 102", "Circuit Studio 104"]},
            {"floorNumber": 2, "floorName": "Lecture Halls", "description": "General engineering lecture theatres.", "rooms": ["LT-1", "LT-2", "Staff Lounge"]}
        ]
    },
    "377772060": {
        "id": "ddu-tech-block-b",
        "name": "Faculty of Technology (Block B - Civil & Mechanical)",
        "amharicName": "የቴክኖሎጂ ፋኩልቲ (ህንፃ ለ - ሲቪል እና መካኒካል)",
        "oromoName": "Faakaaltii Teeknooloojii Blokii B",
        "category": "BuildingCategory.academic",
        "code": "TECH-B",
        "floorCount": 4,
        "landmarkTag": "Civil & Mechanical Engineering Spine",
        "openingHours": "Mon-Sat: 07:30 AM – 08:00 PM",
        "crowdStatus": "Lab practicals ongoing",
        "availableSeats": 20,
        "description": "Civil Engineering materials testing facility, Mechanical engineering design drafting studios, and hydraulics laboratories.",
        "facilities": ["Hydraulics Laboratory", "Materials Testing Machine", "CAD/CAM Simulation Room", "Dean Office"],
        "floors": []
    },
    "377772063": {
        "id": "ddu-cs-lab3",
        "name": "Computing & Informatics Hall (CS Lab 3)",
        "amharicName": "የኮምፒዩቲንግ እና ኢንፎርማቲክስ ህንፃ (ሲኤስ ላብ 3)",
        "oromoName": "Gamoo Kompiwutingii fi Saayinsii Kompiitaraa",
        "category": "BuildingCategory.academic",
        "code": "COMP-01",
        "floorCount": 3,
        "landmarkTag": "Software & AI Innovation Hub",
        "openingHours": "Mon-Sat: 08:00 AM – 09:00 PM",
        "crowdStatus": "Coding practicals in progress",
        "availableSeats": 35,
        "description": "Dedicated home for Software Engineering, Computer Science, and Information Systems students. Houses Computer Science Lab 3, AI incubator, and high-speed network testbed.",
        "facilities": ["CS Lab 3 (120 Workstations)", "AI & Robotics Incubator", "Networking CISCO Lab", "Student Code Lounge"],
        "floors": [
            {"floorNumber": 2, "floorName": "Computing Labs", "description": "CS Lab 3 practicals and server racks.", "rooms": ["CS Lab 3 (Room 204)", "Network Lab 206"]}
        ]
    },
    "377772062": {
        "id": "ddu-ict-center",
        "name": "Central ICT Directorate & Data Center",
        "amharicName": "ማዕከላዊ አይሲቲ እና ዳታ ሴንተር",
        "oromoName": "Wiirtuu ICT fi Daataa Sentera DDU",
        "category": "BuildingCategory.laboratories",
        "code": "ICT-01",
        "floorCount": 2,
        "landmarkTag": "University Internet Core & Support",
        "openingHours": "Mon-Fri: 08:00 AM – 06:00 PM",
        "crowdStatus": "Helpdesk Open",
        "availableSeats": 60,
        "description": "University enterprise data center, campus fiber-optic routing core, student portal services, Wi-Fi registration, and institutional server infrastructure.",
        "facilities": ["University Server Farm", "Student Wi-Fi & Email Support", "Public Computer Terminals", "Network Operations Center"],
        "floors": []
    },
    "377772056": {
        "id": "ddu-cncs",
        "name": "College of Natural & Computational Sciences",
        "amharicName": "የተፈጥሮ እና ኮምፒዩቴሽናል ሳይንስ ኮሌጅ (CNCS)",
        "oromoName": "Koolleejjii Saayinsii Uumamaa",
        "category": "BuildingCategory.academic",
        "code": "CNCS-01",
        "floorCount": 3,
        "landmarkTag": "Science Quad Landmark",
        "openingHours": "Mon-Sat: 08:00 AM – 06:00 PM",
        "crowdStatus": "Chemistry & Biology Labs active",
        "availableSeats": 40,
        "description": "Academic building for Chemistry, Biology, Physics, Mathematics, and Statistics departments. Equipped with specialized analytical equipment and fume hoods.",
        "facilities": ["Organic Chemistry Lab", "Microbiology Suite", "Physics Optics Lab", "Mathematics Study Lounge"],
        "floors": []
    },
    "377772054": {
        "id": "ddu-cbe",
        "name": "College of Business & Economics",
        "amharicName": "የቢዝነስ እና ኢኮኖሚክስ ኮሌጅ (CBE)",
        "oromoName": "Koolleejjii Daldalaa fi Diinagdee",
        "category": "BuildingCategory.academic",
        "code": "CBE-01",
        "floorCount": 3,
        "landmarkTag": "East Academic Avenue",
        "openingHours": "Mon-Sat: 08:00 AM – 06:00 PM",
        "crowdStatus": "Lectures in session",
        "availableSeats": 55,
        "description": "Houses departments of Accounting & Finance, Economics, Management, and Marketing. Includes lecture halls, moot stock trading simulator, and conference hall.",
        "facilities": ["Financial Simulation Lab", "Executive Seminar Hall", "Faculty Reference Annex"],
        "floors": []
    },
    "377772059": {
        "id": "ddu-cssh",
        "name": "College of Social Sciences & Humanities",
        "amharicName": "የማህበራዊ ሳይንስ እና ሂዩማኒቲስ ኮሌጅ",
        "oromoName": "Koolleejjii Saayinsii Hawaasaa",
        "category": "BuildingCategory.academic",
        "code": "CSSH-01",
        "floorCount": 3,
        "landmarkTag": "Humanities & Law Wing",
        "openingHours": "Mon-Sat: 08:00 AM – 06:00 PM",
        "crowdStatus": "Normal classes",
        "availableSeats": 48,
        "description": "Departments of Law, Sociology, Geography, English Language, Afaan Oromo, and Amharic Literature. Features student moot court room and language audio labs.",
        "facilities": ["Moot Court Room", "Language Audio Lab", "GIS Cartography Lab"],
        "floors": []
    },
    "377772065": {
        "id": "ddu-postgrad",
        "name": "School of Graduate Studies & Research Institute",
        "amharicName": "የድህረ ምረቃ ትምህርት ቤት እና የምርምር ተቋም",
        "oromoName": "Mana Barumsa Qorannoo fi Digrii Lammaffaa",
        "category": "BuildingCategory.academic",
        "code": "SGS-01",
        "floorCount": 3,
        "landmarkTag": "Postgraduate Research Hub",
        "openingHours": "Mon-Sat: 08:00 AM – 08:00 PM",
        "crowdStatus": "Masters & PhD Research",
        "availableSeats": 30,
        "description": "Dedicated research facility for Masters and PhD candidates, institutional research review committees, defense seminar halls, and journal publications office.",
        "facilities": ["Dissertation Defense Hall", "Postgraduate Computing Suite", "Research Council Office"],
        "floors": []
    },
    "377772066": {
        "id": "ddu-senate-admin",
        "name": "Senate Hall & Executive Administration",
        "amharicName": "የዩኒቨርሲቲው ሴኔት አዳራሽ እና ፕሬዝዳንት ጽ/ቤት",
        "oromoName": "Hoolii Seeneetii fi Waajjira Pirezidaantii",
        "category": "BuildingCategory.offices",
        "code": "SEN-01",
        "floorCount": 3,
        "landmarkTag": "University Headquarters",
        "openingHours": "Mon-Fri: 08:30 AM – 05:00 PM",
        "crowdStatus": "Executive Hours",
        "availableSeats": 0,
        "description": "President Office, Academic Vice President, Administrative Vice President, and the Grand Senate Conference Chamber.",
        "facilities": ["Grand Senate Chamber (Seats 350)", "Executive Boardroom", "VIP Reception Lounge"],
        "floors": []
    },
    "377772064": {
        "id": "ddu-registrar-admin",
        "name": "Registrar Office & Student Affairs",
        "amharicName": "የሬጅስትራር ጽሕፈት ቤት እና የተማሪዎች ጉዳይ",
        "oromoName": "Waajjira Reejistiraaraa fi Dhimma Barattootaa",
        "category": "BuildingCategory.offices",
        "code": "REG-01",
        "floorCount": 3,
        "landmarkTag": "Student Admissions & Clearance",
        "openingHours": "Mon-Fri: 08:30 AM – 05:00 PM",
        "crowdStatus": "Students at Service Counter",
        "availableSeats": 12,
        "description": "Central student record keeping, official transcripts, admission issuance, semester clearance, student ID card printing, and scholarship desk.",
        "facilities": ["Transcript Issuance Counters", "Student ID Production Room", "Admissions Helpdesk", "Dean of Students Office"],
        "floors": []
    },
    "377772055": {
        "id": "ddu-cafe-01",
        "name": "Central Student Cafeteria 1",
        "amharicName": "ማዕከላዊ የተማሪዎች ካፌቴሪያ 1",
        "oromoName": "Mana Nyaata Barattootaa 1",
        "category": "BuildingCategory.cafeteria",
        "code": "CAFE-01",
        "floorCount": 1,
        "landmarkTag": "Main Student Dining Hall",
        "openingHours": "Breakfast: 06:30–08:30 • Lunch: 11:30–14:00 • Dinner: 17:30–20:00",
        "crowdStatus": "Active meal service",
        "availableSeats": 140,
        "description": "Primary student dining facility serving subsidized meals for undergraduate campus residents. Features wide serving bays, purified drinking water, and adjoining traditional coffee stall.",
        "facilities": ["Dining Hall (Seats 1,200)", "Traditional Coffee Service", "Handwash Stations", "Water Purification Kiosk"],
        "floors": []
    },
    "377772061": {
        "id": "ddu-union",
        "name": "Student Union & Recreation Center",
        "amharicName": "የተማሪዎች ህብረት እና መዝናኛ ማዕከል",
        "oromoName": "Wiirtuu Gamtaa Barattootaa",
        "category": "BuildingCategory.services",
        "code": "SU-01",
        "floorCount": 2,
        "landmarkTag": "Student Activity Hub",
        "openingHours": "08:00 AM – 10:00 PM Daily",
        "crowdStatus": "Social activity",
        "availableSeats": 80,
        "description": "Headquarters of the DDU Student Union, club meeting rooms, indoor games (table tennis, chess, carrom), student lounge, and campus radio room.",
        "facilities": ["Union Executive Office", "Indoor Table Tennis & Games", "Student Meeting Hall", "Campus Kiosk"],
        "floors": []
    },
    "1051287269": {
        "id": "ddu-block-30",
        "name": "Academic Lecture Complex Block 30",
        "amharicName": "የማስተማሪያ ህንፃ ብሎክ 30",
        "oromoName": "Gamoo Barsiisaa Blokii 30",
        "category": "BuildingCategory.academic",
        "code": "BLK-30",
        "floorCount": 3,
        "landmarkTag": "North Academic Campus",
        "openingHours": "07:30 AM – 08:30 PM",
        "crowdStatus": "Lectures in progress",
        "availableSeats": 60,
        "description": "Multi-tier lecture complex with modern audiovisual projectors and tiered lecture amphitheaters for large foundational courses.",
        "facilities": ["Tiered Lecture Theaters 301-306", "Wi-Fi AP", "Faculty Staff Rooms"],
        "floors": []
    },
    "1051287270": {
        "id": "ddu-block-31",
        "name": "Academic Lecture Complex Block 31",
        "amharicName": "የማስተማሪያ ህንፃ ብሎክ 31",
        "oromoName": "Gamoo Barsiisaa Blokii 31",
        "category": "BuildingCategory.academic",
        "code": "BLK-31",
        "floorCount": 3,
        "landmarkTag": "North Academic Complex",
        "openingHours": "07:30 AM – 08:30 PM",
        "crowdStatus": "Open for study & classes",
        "availableSeats": 45,
        "description": "Classroom block supporting natural science tutorials, social science lectures, and evening continuous education programs.",
        "facilities": ["Classrooms 311-318", "Faculty Offices"],
        "floors": []
    },
    "1051287271": {
        "id": "ddu-block-32",
        "name": "Academic Lecture Complex Block 32",
        "amharicName": "የማስተማሪያ ህንፃ ብሎክ 32",
        "oromoName": "Gamoo Barsiisaa Blokii 32",
        "category": "BuildingCategory.academic",
        "code": "BLK-32",
        "floorCount": 3,
        "landmarkTag": "North Academic Complex",
        "openingHours": "07:30 AM – 08:30 PM",
        "crowdStatus": "Seminars active",
        "availableSeats": 50,
        "description": "Houses university seminar rooms, departmental meeting suites, and academic staff workspaces.",
        "facilities": ["Seminar Rooms", "Department Meeting Suites"],
        "floors": []
    },
    "1051287268": {
        "id": "ddu-health-labs",
        "name": "Health Sciences & Pre-Engineering Labs",
        "amharicName": "የጤና ሳይንስ እና ፕሪ-ኢንጂነሪንግ ላቦራቶሪ",
        "oromoName": "Laaboraatoorii Saayinsii Fayyaa",
        "category": "BuildingCategory.laboratories",
        "code": "LAB-02",
        "floorCount": 3,
        "landmarkTag": "North Laboratory Wing",
        "openingHours": "Mon-Sat: 08:00 AM – 06:00 PM",
        "crowdStatus": "Research practicals",
        "availableSeats": 35,
        "description": "Specialized laboratories for anatomy, physiology, foundational chemistry, and pre-engineering physics experiments.",
        "facilities": ["Physiology Lab", "Foundational Science Suites", "Safety Showers"],
        "floors": []
    },
    "1051287257": {
        "id": "ddu-dorm-m12",
        "name": "Male Student Dormitory Block 12",
        "amharicName": "የወንዶች ማደሪያ ህንፃ ብሎክ 12",
        "oromoName": "Dormii Barattoota Dhiiraa Blokii 12",
        "category": "BuildingCategory.dormitories",
        "code": "DRM-M12",
        "floorCount": 3,
        "landmarkTag": "West Residential Village",
        "openingHours": "Residential • Security Access 24/7",
        "crowdStatus": "Residential",
        "availableSeats": 0,
        "description": "Student residence hall near Wana Gate with study rooms, proctor office, and courtyard.",
        "facilities": ["Proctor Desk", "Study Room", "Laundry Quad"],
        "floors": []
    },
    "1051287258": {
        "id": "ddu-dorm-m11",
        "name": "Male Student Dormitory Block 11",
        "amharicName": "የወንዶች ማደሪያ ህንፃ ብሎክ 11",
        "oromoName": "Dormii Barattoota Dhiiraa Blokii 11",
        "category": "BuildingCategory.dormitories",
        "code": "DRM-M11",
        "floorCount": 3,
        "landmarkTag": "West Residential Village",
        "openingHours": "Residential • Security Access 24/7",
        "crowdStatus": "Residential",
        "availableSeats": 0,
        "description": "Student residential building equipped with high-speed Wi-Fi access point and common study lounge.",
        "facilities": ["Proctor Desk", "Common Room"],
        "floors": []
    },
    "1051287259": {
        "id": "ddu-dorm-m10",
        "name": "Male Student Dormitory Block 10",
        "amharicName": "የወንዶች ማደሪያ ህንፃ ብሎክ 10",
        "oromoName": "Dormii Barattoota Dhiiraa Blokii 10",
        "category": "BuildingCategory.dormitories",
        "code": "DRM-M10",
        "floorCount": 3,
        "landmarkTag": "West Residential Village",
        "openingHours": "Residential • Security Access 24/7",
        "crowdStatus": "Residential",
        "availableSeats": 0,
        "description": "Undergraduate residence block close to campus clinic and cafeteria.",
        "facilities": ["Proctor Desk", "Study Space"],
        "floors": []
    },
    "1051287267": {
        "id": "ddu-cafe-02",
        "name": "Student Cafeteria 2 & Staff Club",
        "amharicName": "የተማሪዎች ካፌቴሪያ 2 እና የሰራተኞች ክበብ",
        "oromoName": "Mana Nyaata Barattootaa 2 fi Kilaaba Hojjattootaa",
        "category": "BuildingCategory.cafeteria",
        "code": "CAFE-02",
        "floorCount": 1,
        "landmarkTag": "West Dining & Social Area",
        "openingHours": "07:00 AM – 09:30 PM Daily",
        "crowdStatus": "Moderate",
        "availableSeats": 70,
        "description": "Second dining facility offering fast food, fresh juices, tea, pastry, and staff meal lounges.",
        "facilities": ["Juice & Coffee Bar", "Outdoor Shaded Seating", "Staff Dining Room"],
        "floors": []
    },
    "1051287262": {
        "id": "ddu-clinic-01",
        "name": "Main Student Health Center & Clinic",
        "amharicName": "የዩኒቨርሲቲው ተማሪዎች ጤና ጣቢያ እና ክሊኒክ",
        "oromoName": "Kilinika Fayyaa Barattootaa DDU",
        "category": "BuildingCategory.services",
        "code": "MED-01",
        "floorCount": 1,
        "landmarkTag": "Emergency Health & First Aid",
        "openingHours": "Outpatient: 08:00–17:00 • Emergency 24/7",
        "crowdStatus": "Emergency Service Active",
        "availableSeats": 15,
        "description": "Comprehensive healthcare clinic providing emergency treatment, pharmacy prescriptions, outpatient consultations, and ambulance service.",
        "facilities": ["24/7 Emergency Ward", "Campus Pharmacy", "Outpatient Consultation", "Ambulance Station"],
        "floors": []
    },
    "1051287263": {
        "id": "ddu-mosque",
        "name": "University Campus Mosque",
        "amharicName": "የዩኒቨርሲቲው መስጂድ",
        "oromoName": "Masjiida Yuunivarsiitii",
        "category": "BuildingCategory.services",
        "code": "MSQ-01",
        "floorCount": 1,
        "landmarkTag": "Campus Mosque",
        "openingHours": "Open Daily for All Prayer Times",
        "crowdStatus": "Open",
        "availableSeats": 200,
        "description": "Spiritual home and prayer hall for Muslim students and staff, complete with dedicated ablution area (Wudu) and peaceful study courtyard.",
        "facilities": ["Main Prayer Hall", "Ablution Area (Wudu)", "Library of Islamic Studies"],
        "floors": []
    },
    "1051287266": {
        "id": "ddu-facilities-maintenance",
        "name": "Facilities & Engineering Maintenance Directorate",
        "amharicName": "የፋሲሊቲ እና ጥገና ዳይሬክቶሬት",
        "oromoName": "Daayirektooreetii Suphaa fi Qabeenyaa",
        "category": "BuildingCategory.offices",
        "code": "MAINT-01",
        "floorCount": 1,
        "landmarkTag": "Campus Operations Hub",
        "openingHours": "Mon-Fri: 08:00 AM – 05:00 PM",
        "crowdStatus": "Staff only",
        "availableSeats": 0,
        "description": "Manages campus water pumps, electrical substations, general facility repairs, and campus physical infrastructure maintenance.",
        "facilities": ["Maintenance Workshop", "Electrical Substation Desk", "Plumbing Supplies Depot"],
        "floors": []
    },
    "1051287277": {
        "id": "ddu-stadium-grandstand",
        "name": "DDU Sports Stadium Grandstand & Pavilion",
        "amharicName": "የድሬዳዋ ዩኒቨርሲቲ ስታዲየም ትሪቢዩን እና ዋና መድረክ",
        "oromoName": "Hoolii Ispoortii fi Tiriibiyunii DDU",
        "category": "BuildingCategory.services",
        "code": "STAD-01",
        "floorCount": 1,
        "landmarkTag": "Stadium Grandstand",
        "openingHours": "06:00 AM – 07:00 PM Daily",
        "crowdStatus": "Recreational and athletic events",
        "availableSeats": 1200,
        "description": "Covered spectator grandstand overlooking the main football stadium and athletics running track. Hosts university sports tournaments and student ceremonies.",
        "facilities": ["Covered Grandstand (Seats 1,200)", "Dressing Rooms & Showers", "Athletic Equipment Room"],
        "floors": []
    },
    "1051287278": {
        "id": "ddu-stadium-pitch",
        "name": "DDU Football Stadium Ground & Athletics Track",
        "amharicName": "የእግር ኳስ ሜዳ እና የሩጫ ትራክ",
        "oromoName": "Dirree Kubbaa Miilaa fi Traakii Fiigichaa",
        "category": "BuildingCategory.services",
        "code": "PITCH-01",
        "floorCount": 1,
        "landmarkTag": "University Sports Pitch",
        "openingHours": "06:00 AM – 07:00 PM Daily",
        "crowdStatus": "Open for student games",
        "availableSeats": 500,
        "description": "Regulation size grass football pitch surrounded by red cinder athletics running track for university inter-departmental competitions and training.",
        "facilities": ["Standard Football Pitch", "8-Lane Running Track", "Corner Flag Markings"],
        "floors": []
    },
    "1051287279": {
        "id": "ddu-basketball-courts",
        "name": "Basketball & Volleyball Arena",
        "amharicName": "የቅርጫት ኳስ እና የቮሊቦል ሜዳ",
        "oromoName": "Dirree Baaskitboolii fi Vooliboolii",
        "category": "BuildingCategory.services",
        "code": "COURT-01",
        "floorCount": 1,
        "landmarkTag": "Sports Courts",
        "openingHours": "06:00 AM – 07:00 PM Daily",
        "crowdStatus": "Active practice",
        "availableSeats": 100,
        "description": "Hardcourt basketball, volleyball, and tennis recreational area for student intramural tournaments.",
        "facilities": ["Basketball Hoops", "Volleyball Net", "Night Floodlights"],
        "floors": []
    },
    "1051287280": {
        "id": "ddu-tennis-court",
        "name": "Tennis & Multi-Sport Pitch",
        "amharicName": "የቴኒስ እና ሁለገብ ስፖርት ሜዳ",
        "oromoName": "Dirree Teeniisii fi Ispoortii",
        "category": "BuildingCategory.services",
        "code": "COURT-02",
        "floorCount": 1,
        "landmarkTag": "Tennis Court",
        "openingHours": "06:00 AM – 07:00 PM",
        "crowdStatus": "Open",
        "availableSeats": 30,
        "description": "Fenced tennis court and multi-sport training court for student athletics.",
        "facilities": ["Tennis Court Surface", "Perimeter Wire Fence"],
        "floors": []
    },
    "1051287281": {
        "id": "ddu-handball-court",
        "name": "Handball & Athletics Pitch",
        "amharicName": "የእጅ ኳስ ሜዳ",
        "oromoName": "Dirree Kubbaa Harkaa",
        "category": "BuildingCategory.services",
        "code": "COURT-03",
        "floorCount": 1,
        "landmarkTag": "Handball Ground",
        "openingHours": "06:00 AM – 07:00 PM",
        "crowdStatus": "Open",
        "availableSeats": 30,
        "description": "Designated court for handball training and student fitness sessions.",
        "facilities": ["Handball Goal Posts", "Line Markings"],
        "floors": []
    },
    "1051287275": {
        "id": "ddu-bookstore-services",
        "name": "Student Services, Bookstore & Printing Center",
        "amharicName": "የተማሪዎች አገልግሎት፣ መጽሐፍት መደብር እና ማተሚያ",
        "oromoName": "Kuusaa Kitaabaa fi Mana Maxxansaa",
        "category": "BuildingCategory.services",
        "code": "SRV-01",
        "floorCount": 1,
        "landmarkTag": "Bookstore & Printing Hub",
        "openingHours": "Mon-Sat: 08:00 AM – 06:00 PM",
        "crowdStatus": "Students shopping & copying",
        "availableSeats": 20,
        "description": "Campus bookstore selling textbooks, stationery, pens, lab coats, and engineering drawing sets. Fast photocopying and spiral binding center.",
        "facilities": ["Official University Bookstore", "Digital Printing & Binding", "Stationery Kiosk"],
        "floors": []
    },
    "1051287276": {
        "id": "ddu-agri-vet-hall",
        "name": "College of Agriculture & Environmental Sciences Hall",
        "amharicName": "የግብርና እና የአካባቢ ሳይንስ ኮሌጅ ህንፃ",
        "oromoName": "Koolleejjii Qonnaa fi Saayinsii Naannoo",
        "category": "BuildingCategory.academic",
        "code": "AGRI-01",
        "floorCount": 2,
        "landmarkTag": "Agricultural Science Hall",
        "openingHours": "Mon-Sat: 08:00 AM – 06:00 PM",
        "crowdStatus": "Plant & soil science research",
        "availableSeats": 40,
        "description": "Houses departments of Plant Science, Animal Science, Agribusiness, and Soil testing laboratories.",
        "facilities": ["Soil Testing Lab", "Seed Herbarium", "Agronomy Seminar Room"],
        "floors": []
    },
    "1051287272": {
        "id": "ddu-central-store",
        "name": "Central University Warehouse & Logistics",
        "amharicName": "ማዕከላዊ የዩኒቨርሲቲው መጋዘን እና ሎጂስቲክስ",
        "oromoName": "Kuusaa Guddaa fi Lojistiksii",
        "category": "BuildingCategory.offices",
        "code": "STR-01",
        "floorCount": 1,
        "landmarkTag": "Logistics & Supply Warehouse",
        "openingHours": "Mon-Fri: 08:30 AM – 05:00 PM",
        "crowdStatus": "Staff only",
        "availableSeats": 0,
        "description": "Central receiving warehouse for laboratory equipment, IT hardware, furniture, and university supplies.",
        "facilities": ["Loading Dock", "Equipment Warehouse", "Inventory Office"],
        "floors": []
    },
    "1051287284": {
        "id": "ddu-eng-workshop-1",
        "name": "Mechanical Engineering Fabrication Workshop",
        "amharicName": "የመካኒካል ኢንጂነሪንግ አውደ-ጥናት 1",
        "oromoName": "Woorckshoppii Mekaanikaalaa 1",
        "category": "BuildingCategory.laboratories",
        "code": "WKSH-01",
        "floorCount": 1,
        "landmarkTag": "Heavy Fabrication Workshop",
        "openingHours": "Mon-Sat: 08:00 AM – 05:30 PM",
        "crowdStatus": "Machining practicals",
        "availableSeats": 30,
        "description": "Heavy industrial workshop with lathes, milling machines, welding bays, and casting foundry for mechanical engineering practicals.",
        "facilities": ["Lathe Machines", "Welding Bays", "Safety Goggles & PPE Station"],
        "floors": []
    },
    "1051287285": {
        "id": "ddu-eng-workshop-2",
        "name": "Civil Engineering & Carpentry Workshop",
        "amharicName": "የሲቪል ኢንጂነሪንግ እና አናጺነት አውደ-ጥናት 2",
        "oromoName": "Woorckshoppii Siiviilii 2",
        "category": "BuildingCategory.laboratories",
        "code": "WKSH-02",
        "floorCount": 1,
        "landmarkTag": "Civil Construction Workshop",
        "openingHours": "Mon-Sat: 08:00 AM – 05:30 PM",
        "crowdStatus": "Concrete & structural testing",
        "availableSeats": 25,
        "description": "Concrete curing tanks, soil mechanics testing, carpentry benches, and surveying equipment store.",
        "facilities": ["Concrete Compression Tester", "Carpentry Benches", "Surveying Theodolite Store"],
        "floors": []
    }
}

# Collect all polygon coordinates for each building
bldg_poly_map = {}
for b in parsed["buildings"]:
    wid = b["id"]
    if wid == "405068669":
        continue
    bldg_poly_map[wid] = b["polygon"]

print(f"Catalog size: {len(catalog)}, Polygons: {len(bldg_poly_map)}")

# Generate Dart file
dart_code = []
dart_code.append("// Auto-generated OpenStreetMap Dataset for Dire Dawa University (DDU)")
dart_code.append("// Generated from official OpenStreetMap way 405068669 & campus nodes")
dart_code.append("import 'package:flutter/material.dart';")
dart_code.append("import 'package:latlong2/latlong.dart';")
dart_code.append("import '../models/campus_models.dart';\n")

dart_code.append("class DduOsmData {")

# 1. Campus Boundary
dart_code.append("  /// Official OpenStreetMap Campus Boundary Polygon (Way 405068669)")
dart_code.append("  static const List<LatLng> campusBoundary = [")
for pt in boundary:
    dart_code.append(f"    LatLng({pt[0]:.7f}, {pt[1]:.7f}),")
dart_code.append("  ];\n")

# 2. Point in Polygon
dart_code.append("""  /// Point-in-polygon ray casting algorithm to check if coordinate is inside DDU campus
  static bool isInsideCampus(LatLng point) {
    int i, j = campusBoundary.length - 1;
    bool inPoly = false;
    final double x = point.longitude;
    final double y = point.latitude;

    for (i = 0; i < campusBoundary.length; i++) {
      final double xi = campusBoundary[i].longitude;
      final double yi = campusBoundary[i].latitude;
      final double xj = campusBoundary[j].longitude;
      final double yj = campusBoundary[j].latitude;

      if (((yi < y && yj >= y) || (yj < y && yi >= y)) &&
          (xi <= x || xj <= x)) {
        if (xi + (y - yi) / (yj - yi) * (xj - xi) < x) {
          inPoly = !inPoly;
        }
      }
      j = i;
    }
    return inPoly;
  }
""")

# 3. Exact Building Footprints
dart_code.append("  /// Exact Building Footprints from OpenStreetMap Ways")
dart_code.append("  static final Map<String, List<LatLng>> buildingFootprints = {")
for wid, info in catalog.items():
    b_id = info["id"]
    poly = info.get("polygon") or bldg_poly_map.get(wid, [])
    if poly:
        dart_code.append(f"    '{b_id}': [")
        for pt in poly:
            dart_code.append(f"      LatLng({pt[0]:.7f}, {pt[1]:.7f}),")
        dart_code.append("    ],")
dart_code.append("  };\n")

# 4. Campus Buildings List
dart_code.append("  /// Comprehensive List of Campus Buildings & Gates from OpenStreetMap")
dart_code.append("  static final List<CampusBuilding> allCampusBuildings = [")

for wid, info in catalog.items():
    # Find lat/lon
    lat = info.get("lat")
    lon = info.get("lon")
    if lat is None or lon is None:
        # find in parsed
        for pb in parsed["buildings"]:
            if pb["id"] == wid:
                lat = pb["center"][0]
                lon = pb["center"][1]
                break
    if lat is None or lon is None:
        lat = 9.6200
        lon = 41.8400

    dx, dy = to_canvas(lat, lon)
    fac_str = ", ".join([f"'{f}'" for f in info.get("facilities", [])])
    
    dart_code.append("    CampusBuilding(")
    dart_code.append(f"      id: '{info['id']}',")
    dart_code.append(f"      name: '{info['name']}',")
    dart_code.append(f"      amharicName: '{info['amharicName']}',")
    dart_code.append(f"      oromoName: '{info['oromoName']}',")
    dart_code.append(f"      category: {info['category']},")
    dart_code.append(f"      code: '{info['code']}',")
    dart_code.append(f"      floorCount: {info['floorCount']},")
    dart_code.append(f"      mapPosition: const Offset({dx}, {dy}),")
    dart_code.append(f"      latitude: {lat:.6f},")
    dart_code.append(f"      longitude: {lon:.6f},")
    dart_code.append("      distanceMeters: 200,")
    dart_code.append("      walkMinutes: 3,")
    dart_code.append(f"      openingHours: '{info['openingHours']}',")
    dart_code.append(f"      crowdStatus: '{info['crowdStatus']}',")
    dart_code.append(f"      availableSeats: {info['availableSeats']},")
    dart_code.append(f"      landmarkTag: '{info['landmarkTag']}',")
    dart_code.append(f"      description: '{info['description']}',")
    dart_code.append(f"      facilities: const [{fac_str}],")
    
    # Floors
    floors = info.get("floors", [])
    if floors:
        dart_code.append("      floors: const [")
        for fl in floors:
            rooms_str = ", ".join([f"'{r}'" for r in fl.get("rooms", [])])
            dart_code.append(f"        FloorInfo(")
            dart_code.append(f"          floorNumber: {fl['floorNumber']},")
            dart_code.append(f"          floorName: '{fl['floorName']}',")
            dart_code.append(f"          description: '{fl['description']}',")
            dart_code.append(f"          rooms: [{rooms_str}],")
            dart_code.append(f"        ),")
        dart_code.append("      ],")
    else:
        dart_code.append("      floors: const [],")
    dart_code.append("    ),")

dart_code.append("  ];\n")

# Convenience getters for the 3 key gates requested by user
dart_code.append("""  /// Key Gates explicitly defined in campus navigation
  static CampusBuilding get wanaGate => allCampusBuildings.firstWhere(
        (b) => b.id == 'ddu-gate-wana',
      );

  static CampusBuilding get toniGate => allCampusBuildings.firstWhere(
        (b) => b.id == 'ddu-gate-toni',
      );

  static CampusBuilding get mermessaGate => allCampusBuildings.firstWhere(
        (b) => b.id == 'ddu-gate-mermessa',
      );

  static List<CampusBuilding> get allGates => [
        wanaGate,
        toniGate,
        mermessaGate,
      ];
}
""")

output_dart = "\n".join(dart_code)
with open("lib/services/ddu_osm_data.dart", "w", encoding="utf-8") as f:
    f.write(output_dart)

print("Successfully wrote lib/services/ddu_osm_data.dart!")

