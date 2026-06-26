--[[
	DistrictDefinitions — layout data for all 12 city districts.
	Each district specifies origin position, zone size, theme colors, and prop placements.
]]

local Constants = require(script.Parent.Parent.Constants)

local DistrictDefinitions = {}

export type PropPlacement = {
	Type: string,
	Offset: Vector3,
	Rotation: number?,
	Name: string?,
}

export type DistrictDef = {
	Id: string,
	Name: string,
	District: string,
	Origin: Vector3,
	ZoneSize: Vector3,
	ThemeColor: Color3,
	BuildingColor: Color3,
	Props: { PropPlacement },
}

DistrictDefinitions.All = {
	-- CENTRAL PLAZA (spawn hub)
	{
		Id = "plaza_01",
		Name = "PlazaModule",
		District = Constants.District.Plaza,
		Origin = Vector3.new(0, 0, 0),
		ZoneSize = Vector3.new(90, 30, 90),
		ThemeColor = Color3.fromRGB(190, 185, 175),
		BuildingColor = Color3.fromRGB(160, 155, 150),
		Props = {
			{ Type = "Landmark", Offset = Vector3.new(0, 0, 0), Name = "CentralStatue" },
			{ Type = "Fountain", Offset = Vector3.new(18, 0, 5) },
			{ Type = "Bench", Offset = Vector3.new(-12, 0, 8), Rotation = math.rad(90) },
			{ Type = "Bench", Offset = Vector3.new(12, 0, -10), Rotation = math.rad(-45) },
			{ Type = "VendingMachine", Offset = Vector3.new(-20, 0, -15), Rotation = math.rad(45) },
			{ Type = "VendingMachine", Offset = Vector3.new(22, 0, 18), Rotation = math.rad(-120) },
			{ Type = "Bell", Offset = Vector3.new(-25, 0, 20) },
			{ Type = "StreetLamp", Offset = Vector3.new(30, 0, 30) },
			{ Type = "StreetLamp", Offset = Vector3.new(-30, 0, -30) },
			{ Type = "StreetLamp", Offset = Vector3.new(30, 0, -30) },
			{ Type = "StreetLamp", Offset = Vector3.new(-30, 0, 30) },
			{ Type = "SpawnPoint", Offset = Vector3.new(-8, 0, -8) },
			{ Type = "SpawnPoint", Offset = Vector3.new(8, 0, -8) },
			{ Type = "SpawnPoint", Offset = Vector3.new(0, 0, 10) },
			{ Type = "CCTV", Offset = Vector3.new(35, 12, 35), LookAt = Vector3.new(0, 0, 0) },
			{ Type = "Building", Offset = Vector3.new(-35, 0, 0), Size = Vector3.new(20, 14, 25), Name = "PlazaHall" },
			{ Type = "Building", Offset = Vector3.new(35, 0, -5), Size = Vector3.new(18, 10, 20), Name = "InfoCenter" },
		},
	},

	-- PARK
	{
		Id = "park_01",
		Name = "ParkModule",
		District = Constants.District.Park,
		Origin = Vector3.new(130, 0, 0),
		ZoneSize = Vector3.new(100, 25, 100),
		ThemeColor = Color3.fromRGB(80, 140, 70),
		BuildingColor = Color3.fromRGB(100, 120, 80),
		Props = {
			{ Type = "Tree", Offset = Vector3.new(-20, 0, -15) },
			{ Type = "Tree", Offset = Vector3.new(15, 0, -20) },
			{ Type = "Tree", Offset = Vector3.new(-10, 0, 20) },
			{ Type = "Tree", Offset = Vector3.new(25, 0, 10) },
			{ Type = "Tree", Offset = Vector3.new(-25, 0, 5) },
			{ Type = "Bench", Offset = Vector3.new(0, 0, 0), Rotation = 0 },
			{ Type = "Bench", Offset = Vector3.new(10, 0, 15), Rotation = math.rad(60) },
			{ Type = "FlowerBed", Offset = Vector3.new(-15, 0, -5) },
			{ Type = "FlowerBed", Offset = Vector3.new(20, 0, -10) },
			{ Type = "DuckPond", Offset = Vector3.new(0, 0, 25) },
			{ Type = "Litter", Offset = Vector3.new(8, 0, -8) },
			{ Type = "Litter", Offset = Vector3.new(-12, 0, 12) },
			{ Type = "Landmark", Offset = Vector3.new(-30, 0, -25), Name = "ParkGazebo" },
			{ Type = "NPCGuard", Offset = Vector3.new(5, 0, -5), Rotation = 15 },
			{ Type = "CCTV", Offset = Vector3.new(40, 10, 0), LookAt = Vector3.new(130, 0, 0) },
		},
	},

	-- LIBRARY
	{
		Id = "library_01",
		Name = "LibraryModule",
		District = Constants.District.Library,
		Origin = Vector3.new(-130, 0, 0),
		ZoneSize = Vector3.new(70, 30, 70),
		ThemeColor = Color3.fromRGB(140, 120, 90),
		BuildingColor = Color3.fromRGB(130, 110, 85),
		Props = {
			{ Type = "Building", Offset = Vector3.new(0, 0, -10), Size = Vector3.new(40, 16, 30), Name = "Library" },
			{ Type = "Landmark", Offset = Vector3.new(0, 0, 18), Name = "LibraryEntrance" },
			{ Type = "Bench", Offset = Vector3.new(-15, 0, 15), Rotation = math.rad(90) },
			{ Type = "RecycleBin", Offset = Vector3.new(18, 0, 20) },
			{ Type = "StreetLamp", Offset = Vector3.new(-25, 0, 25) },
			{ Type = "StreetLamp", Offset = Vector3.new(25, 0, 25) },
			{ Type = "CCTV", Offset = Vector3.new(-20, 14, 10), LookAt = Vector3.new(-130, 0, 0) },
		},
	},

	-- CAFÉ
	{
		Id = "cafe_01",
		Name = "CafeModule",
		District = Constants.District.Cafe,
		Origin = Vector3.new(70, 0, -100),
		ZoneSize = Vector3.new(65, 25, 65),
		ThemeColor = Color3.fromRGB(180, 130, 90),
		BuildingColor = Color3.fromRGB(170, 120, 80),
		Props = {
			{ Type = "Building", Offset = Vector3.new(0, 0, 0), Size = Vector3.new(28, 8, 22), Name = "Cafe" },
			{ Type = "Bench", Offset = Vector3.new(15, 0, 12), Rotation = math.rad(-30) },
			{ Type = "Bench", Offset = Vector3.new(-12, 0, 10), Rotation = math.rad(30) },
			{ Type = "VendingMachine", Offset = Vector3.new(-20, 0, -15), Rotation = math.rad(180) },
			{ Type = "Landmark", Offset = Vector3.new(20, 0, -18), Name = "CafeSign" },
			{ Type = "StreetLamp", Offset = Vector3.new(0, 0, 25) },
			{ Type = "FlowerBed", Offset = Vector3.new(-18, 0, -10) },
		},
	},

	-- MUSEUM
	{
		Id = "museum_01",
		Name = "MuseumModule",
		District = Constants.District.Museum,
		Origin = Vector3.new(-70, 0, -100),
		ZoneSize = Vector3.new(75, 30, 70),
		ThemeColor = Color3.fromRGB(200, 195, 185),
		BuildingColor = Color3.fromRGB(185, 180, 170),
		Props = {
			{ Type = "Building", Offset = Vector3.new(0, 0, -5), Size = Vector3.new(45, 18, 28), Name = "Museum" },
			{ Type = "Landmark", Offset = Vector3.new(0, 0, 22), Name = "MuseumSteps" },
			{ Type = "Fountain", Offset = Vector3.new(-25, 0, 15) },
			{ Type = "Bench", Offset = Vector3.new(20, 0, 18), Rotation = 0 },
			{ Type = "CCTV", Offset = Vector3.new(-30, 16, 0), LookAt = Vector3.new(-70, 0, -100) },
			{ Type = "NPCGuard", Offset = Vector3.new(5, 0, 20), Rotation = 10 },
		},
	},

	-- MARKET
	{
		Id = "market_01",
		Name = "MarketModule",
		District = Constants.District.Market,
		Origin = Vector3.new(100, 0, 100),
		ZoneSize = Vector3.new(85, 25, 85),
		ThemeColor = Color3.fromRGB(200, 160, 80),
		BuildingColor = Color3.fromRGB(180, 140, 70),
		Props = {
			{ Type = "Building", Offset = Vector3.new(-20, 0, 0), Size = Vector3.new(15, 7, 12), Name = "StallA" },
			{ Type = "Building", Offset = Vector3.new(0, 0, 0), Size = Vector3.new(15, 7, 12), Name = "StallB" },
			{ Type = "Building", Offset = Vector3.new(20, 0, 0), Size = Vector3.new(15, 7, 12), Name = "StallC" },
			{ Type = "Landmark", Offset = Vector3.new(0, 0, -25), Name = "MarketArch" },
			{ Type = "VendingMachine", Offset = Vector3.new(-25, 0, 20), Rotation = math.rad(90) },
			{ Type = "RecycleBin", Offset = Vector3.new(25, 0, 22) },
			{ Type = "Litter", Offset = Vector3.new(10, 0, 15) },
			{ Type = "Mailbox", Offset = Vector3.new(-15, 0, -20) },
			{ Type = "StreetLamp", Offset = Vector3.new(30, 0, -30) },
			{ Type = "StreetLamp", Offset = Vector3.new(-30, 0, 30) },
			{ Type = "CCTV", Offset = Vector3.new(35, 11, 35), LookAt = Vector3.new(100, 0, 100) },
		},
	},

	-- OFFICE
	{
		Id = "office_01",
		Name = "OfficeModule",
		District = Constants.District.Office,
		Origin = Vector3.new(0, 0, -130),
		ZoneSize = Vector3.new(70, 40, 65),
		ThemeColor = Color3.fromRGB(120, 130, 145),
		BuildingColor = Color3.fromRGB(110, 120, 135),
		Props = {
			{ Type = "Building", Offset = Vector3.new(0, 0, -8), Size = Vector3.new(35, 28, 30), Name = "OfficeTower" },
			{ Type = "Landmark", Offset = Vector3.new(0, 0, 18), Name = "OfficeLobby" },
			{ Type = "VendingMachine", Offset = Vector3.new(22, 0, 10), Rotation = math.rad(-90) },
			{ Type = "RecycleBin", Offset = Vector3.new(-20, 0, 12) },
			{ Type = "NPCGuard", Offset = Vector3.new(0, 0, 15), Rotation = 20 },
			{ Type = "CCTV", Offset = Vector3.new(-28, 20, 5), LookAt = Vector3.new(0, 0, -130) },
			{ Type = "CCTV", Offset = Vector3.new(28, 20, 5), LookAt = Vector3.new(0, 0, -130) },
		},
	},

	-- APARTMENT
	{
		Id = "apartment_01",
		Name = "ApartmentModule",
		District = Constants.District.Apartment,
		Origin = Vector3.new(0, 0, 130),
		ZoneSize = Vector3.new(75, 35, 70),
		ThemeColor = Color3.fromRGB(150, 130, 120),
		BuildingColor = Color3.fromRGB(140, 120, 110),
		Props = {
			{ Type = "Building", Offset = Vector3.new(-18, 0, 0), Size = Vector3.new(22, 22, 18), Name = "ApartmentA" },
			{ Type = "Building", Offset = Vector3.new(18, 0, 0), Size = Vector3.new(22, 22, 18), Name = "ApartmentB" },
			{ Type = "Bench", Offset = Vector3.new(0, 0, 22), Rotation = 0 },
			{ Type = "Mailbox", Offset = Vector3.new(-8, 0, 25) },
			{ Type = "Mailbox", Offset = Vector3.new(8, 0, 25) },
			{ Type = "StreetLamp", Offset = Vector3.new(-30, 0, 20) },
			{ Type = "StreetLamp", Offset = Vector3.new(30, 0, 20) },
			{ Type = "Litter", Offset = Vector3.new(5, 0, 18) },
		},
	},

	-- PLAYGROUND
	{
		Id = "playground_01",
		Name = "PlaygroundModule",
		District = Constants.District.Playground,
		Origin = Vector3.new(-120, 0, 100),
		ZoneSize = Vector3.new(70, 20, 70),
		ThemeColor = Color3.fromRGB(100, 160, 200),
		BuildingColor = Color3.fromRGB(200, 100, 100),
		Props = {
			{ Type = "Landmark", Offset = Vector3.new(0, 0, 0), Name = "PlayStructure" },
			{ Type = "Bench", Offset = Vector3.new(-18, 0, 15), Rotation = math.rad(45) },
			{ Type = "Tree", Offset = Vector3.new(20, 0, -15) },
			{ Type = "Tree", Offset = Vector3.new(-20, 0, -18) },
			{ Type = "FlowerBed", Offset = Vector3.new(15, 0, 18) },
			{ Type = "RecycleBin", Offset = Vector3.new(-15, 0, -10) },
		},
	},

	-- ROOFTOP (elevated)
	{
		Id = "rooftop_01",
		Name = "RooftopModule",
		District = Constants.District.Rooftop,
		Origin = Vector3.new(0, 35, -130),
		ZoneSize = Vector3.new(50, 15, 45),
		ThemeColor = Color3.fromRGB(100, 105, 115),
		BuildingColor = Color3.fromRGB(90, 95, 105),
		Props = {
			{ Type = "Platform", Offset = Vector3.new(0, 0, 0), Size = Vector3.new(45, 1, 40) },
			{ Type = "Landmark", Offset = Vector3.new(0, 1, 0), Name = "RooftopView" },
			{ Type = "Bench", Offset = Vector3.new(-12, 1, 10), Rotation = math.rad(90) },
			{ Type = "CCTV", Offset = Vector3.new(18, 3, -15), LookAt = Vector3.new(0, 35, -130) },
			{ Type = "Stairs", Offset = Vector3.new(0, -17, 25) },
		},
	},

	-- BRIDGE
	{
		Id = "bridge_01",
		Name = "BridgeModule",
		District = Constants.District.Bridge,
		Origin = Vector3.new(0, 8, 65),
		ZoneSize = Vector3.new(30, 20, 120),
		ThemeColor = Color3.fromRGB(130, 130, 140),
		BuildingColor = Color3.fromRGB(120, 120, 130),
		Props = {
			{ Type = "BridgeDeck", Offset = Vector3.new(0, 0, 0), Size = Vector3.new(14, 1, 110) },
			{ Type = "Landmark", Offset = Vector3.new(0, 2, 0), Name = "BridgeCenter" },
			{ Type = "StreetLamp", Offset = Vector3.new(8, 2, -40) },
			{ Type = "StreetLamp", Offset = Vector3.new(-8, 2, 40) },
			{ Type = "CCTV", Offset = Vector3.new(12, 6, 0), LookAt = Vector3.new(0, 8, 65) },
		},
	},

	-- FOUNTAIN SQUARE (secondary plaza)
	{
		Id = "fountain_01",
		Name = "FountainModule",
		District = Constants.District.Fountain,
		Origin = Vector3.new(-100, 0, 0),
		ZoneSize = Vector3.new(55, 20, 55),
		ThemeColor = Color3.fromRGB(170, 190, 210),
		BuildingColor = Color3.fromRGB(160, 175, 195),
		Props = {
			{ Type = "Fountain", Offset = Vector3.new(0, 0, 0) },
			{ Type = "Fountain", Offset = Vector3.new(18, 0, 12) },
			{ Type = "Bench", Offset = Vector3.new(-15, 0, -10), Rotation = 0 },
			{ Type = "Bench", Offset = Vector3.new(15, 0, -12), Rotation = math.rad(180) },
			{ Type = "Landmark", Offset = Vector3.new(0, 0, -20), Name = "FountainArch" },
			{ Type = "StreetLamp", Offset = Vector3.new(-22, 0, 22) },
			{ Type = "StreetLamp", Offset = Vector3.new(22, 0, -22) },
		},
	},
}

--- Returns all district definitions.
--- @return { DistrictDef }
function DistrictDefinitions.getAll()
	return DistrictDefinitions.All
end

return DistrictDefinitions
