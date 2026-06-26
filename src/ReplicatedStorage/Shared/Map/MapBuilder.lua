--[[
	MapBuilder — assembles the full city from district definitions and AssetFactory props.
	Runs once on server startup. Clears placeholder modules and builds production map.
]]

local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local Constants = require(script.Parent.Parent.Constants)
local AssetFactory = require(script.Parent.AssetFactory)
local DistrictDefinitions = require(script.Parent.DistrictDefinitions)
local MapModule = require(script.Parent.MapModule)
local Palette = require(script.Parent.ColorPalette)
local PropDetail = require(script.Parent.PropDetail)

local MapBuilder = {}

--- Places a single prop based on placement definition.
--- @param propType string
--- @param worldPos Vector3
--- @param prop table
--- @param folders table
--- @param themeColor Color3
function MapBuilder._placeProp(propType: string, worldPos: Vector3, prop: any, folders: { [string]: Folder }, themeColor: Color3)
	local rotation = prop.Rotation or 0

	if propType == "Tree" then
		AssetFactory.createTree(worldPos, folders.Trees)
	elseif propType == "Bench" then
		AssetFactory.createBench(worldPos, rotation, folders.Benches)
	elseif propType == "Fountain" then
		AssetFactory.createFountain(worldPos, folders.Fountains)
	elseif propType == "VendingMachine" then
		AssetFactory.createVendingMachine(worldPos, rotation, folders.VendingMachines)
	elseif propType == "Bell" then
		AssetFactory.createBell(worldPos, folders.Bells)
	elseif propType == "Landmark" then
		AssetFactory.createLandmark(worldPos, prop.Name or "Landmark", folders.Landmarks)
	elseif propType == "FlowerBed" then
		AssetFactory.createFlowerBed(worldPos, folders.Interactables)
	elseif propType == "Litter" then
		AssetFactory.createLitter(worldPos, folders.Interactables)
	elseif propType == "RecycleBin" then
		AssetFactory.createRecycleBin(worldPos, folders.Interactables)
	elseif propType == "Mailbox" then
		AssetFactory.createMailbox(worldPos, folders.Interactables)
	elseif propType == "DuckPond" then
		AssetFactory.createDuckPond(worldPos, folders.Interactables)
	elseif propType == "StreetLamp" then
		AssetFactory.createStreetLamp(worldPos, folders.Decor)
	elseif propType == "SpawnPoint" then
		AssetFactory.createSpawnPoint(worldPos, folders.SpawnPoints)
	elseif propType == "NPCGuard" then
		local guard = AssetFactory.createNPCGuard(worldPos, prop.Rotation or 15, folders.NPCs)
		CollectionService:AddTag(guard, Constants.Tags.NPCGuard)
	elseif propType == "CCTV" then
		local cam = AssetFactory.createCCTVCamera(worldPos, prop.LookAt or worldPos, folders.CCTVCameras)
		CollectionService:AddTag(cam.PrimaryPart or cam:FindFirstChildWhichIsA("BasePart"), Constants.Tags.CCTVCamera)
	elseif propType == "Building" then
		AssetFactory.createBuilding(worldPos, prop.Size or Vector3.new(20, 12, 20), themeColor, prop.Name or "Building", folders.Buildings)
	elseif propType == "Platform" then
		AssetFactory.createPart({
			Name = "RooftopPlatform",
			Size = prop.Size or Vector3.new(40, 1, 35),
			Position = worldPos + Vector3.new(0, (prop.Size or Vector3.new(40, 1, 35)).Y / 2, 0),
			Color = Color3.fromRGB(100, 105, 110),
			Material = Enum.Material.Concrete,
			Parent = folders.Buildings,
		})
	elseif propType == "Stairs" then
		for step = 0, 8 do
			AssetFactory.createPart({
				Name = "Stair",
				Size = Vector3.new(6, 0.5, 2),
				Position = worldPos + Vector3.new(0, step * 0.5, step * 2),
				Color = Color3.fromRGB(130, 130, 135),
				Material = Enum.Material.Concrete,
				Parent = folders.Buildings,
			})
		end
	elseif propType == "BridgeDeck" then
		local deck = AssetFactory.createPart({
			Name = "BridgeDeck",
			Size = prop.Size or Vector3.new(14, 1, 100),
			Position = worldPos + Vector3.new(0, 0.5, 0),
			Color = Color3.fromRGB(140, 140, 150),
			Material = Enum.Material.Metal,
			Parent = folders.Buildings,
		})
		-- Railings
		for _, x in { -7, 7 } do
			AssetFactory.createPart({
				Name = "Railing",
				Size = Vector3.new(0.3, 3, prop.Size.Z),
				CFrame = deck.CFrame * CFrame.new(x, 2, 0),
				Color = Color3.fromRGB(80, 80, 90),
				Material = Enum.Material.Metal,
				Parent = folders.Buildings,
			})
		end
	end
end

--- Creates folder structure for a district module.
--- @param model Model
--- @return table
function MapBuilder._createFolders(model: Model): { [string]: Folder }
	local folderNames = {
		"Buildings", "Landmarks", "Trees", "Benches", "Bells",
		"VendingMachines", "Fountains", "Interactables", "CCTVCameras",
		"SpawnPoints", "Decor", "NPCs",
	}
	local folders = {}
	for _, name in folderNames do
		local folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = model
		folders[name] = folder
	end
	return folders
end

--- Builds ground tile for a district.
--- @param origin Vector3
--- @param size Vector3
--- @param districtName string
--- @param parent Instance
function MapBuilder._buildGround(origin: Vector3, size: Vector3, districtName: string, parent: Instance)
	local color = Palette.DistrictGround[districtName] or Palette.Stone
	local material = if districtName == "Plaza" or districtName == "Market" then Enum.Material.Slate else Enum.Material.Grass
	AssetFactory.createPart({
		Name = "Ground",
		Size = Vector3.new(size.X, 1, size.Z),
		Position = origin + Vector3.new(0, -0.5, 0),
		Color = color,
		Material = material,
		Parent = parent,
	})
end

--- Adds plaza paver detail at origin.
--- @param origin Vector3
--- @param parent Instance
function MapBuilder._buildPlazaPavers(origin: Vector3, parent: Instance)
	local paverFolder = Instance.new("Folder")
	paverFolder.Name = "Pavers"
	paverFolder.Parent = parent
	for x = -35, 35, 5 do
		for z = -35, 35, 5 do
			if math.abs(x) > 8 or math.abs(z) > 8 then
				PropDetail.createPaver(origin + Vector3.new(x, 0.02, z), Vector3.new(4.8, 0.2, 4.8), paverFolder)
			end
		end
	end
end

--- Builds a single district module.
--- @param def table
--- @param parent Instance
--- @return Model
function MapBuilder.buildDistrict(def: any, parent: Instance): Model
	local model = Instance.new("Model")
	model.Name = def.Name
	model:SetAttribute("DistrictName", def.District)
	model:SetAttribute("ModuleId", def.Id)
	model.Parent = parent

	local folders = MapBuilder._createFolders(model)

	-- Ground
	MapBuilder._buildGround(def.Origin, def.ZoneSize, def.District, model)
	if def.District == Constants.District.Plaza then
		MapBuilder._buildPlazaPavers(def.Origin, model)
	end

	-- District zone
	local zone = AssetFactory.createDistrictZone(def.Origin, def.ZoneSize, def.District, model)

	-- Props
	for _, prop in def.Props do
		local worldPos = def.Origin + prop.Offset
		MapBuilder._placeProp(prop.Type, worldPos, prop, folders, def.BuildingColor)
	end

	MapModule.register(model)
	return model
end

--- Builds connecting roads between districts.
--- @param parent Instance
function MapBuilder.buildRoads(parent: Instance)
	local roads = Instance.new("Folder")
	roads.Name = "Roads"
	roads.Parent = parent

	-- East-west main road
	AssetFactory.createRoad(Vector3.new(0, 0, 0), Vector3.new(280, 0.3, 14), roads)
	-- North-south main road
	AssetFactory.createRoad(Vector3.new(0, 0, 0), Vector3.new(14, 0.3, 280), roads)
	-- Plaza to park connector
	AssetFactory.createRoad(Vector3.new(65, 0, 0), Vector3.new(60, 0.3, 10), roads)
	-- Plaza to library connector
	AssetFactory.createRoad(Vector3.new(-65, 0, 0), Vector3.new(60, 0.3, 10), roads)
end

--- Builds global baseplate.
--- @param parent Instance
function MapBuilder.buildBaseplate(parent: Instance)
	AssetFactory.createPart({
		Name = "CityBaseplate",
		Size = Vector3.new(512, 1, 512),
		Position = Vector3.new(0, -1.5, 0),
		Color = Palette.GrassDark,
		Material = Enum.Material.Grass,
		Parent = parent,
	})
end

--- Builds the meeting hall and security room.
--- @param parent Instance
function MapBuilder.buildGameSystems(parent: Instance)
	local systems = Instance.new("Folder")
	systems.Name = "GameSystems"
	systems.Parent = parent

	-- Meeting amphitheater near plaza
	local meetingFolder = Instance.new("Folder")
	meetingFolder.Name = "MeetingArea"
	meetingFolder.Parent = systems

	local tablePart = AssetFactory.createPart({
		Name = "MeetingTable",
		Size = Vector3.new(16, 1.2, 10),
		Position = Vector3.new(0, 1, -45),
		Color = Color3.fromRGB(80, 55, 35),
		Material = Enum.Material.Wood,
		Parent = meetingFolder,
	})
	CollectionService:AddTag(tablePart, Constants.Tags.MeetingTable)

	for i = 1, 12 do
		local angle = (i / 12) * math.pi * 2
		local radius = 14
		AssetFactory.createBench(
			Vector3.new(math.cos(angle) * radius, 0, -45 + math.sin(angle) * radius),
			angle + math.pi / 2,
			meetingFolder
		)
	end

	-- Security room
	local securityModel = Instance.new("Model")
	securityModel.Name = "SecurityRoom"
	securityModel.Parent = systems
	CollectionService:AddTag(securityModel, Constants.Tags.SecurityRoom)

	local room = AssetFactory.createBuilding(
		Vector3.new(55, 0, -45),
		Vector3.new(16, 8, 14),
		Color3.fromRGB(40, 45, 55),
		"SecurityRoom",
		securityModel
	)

	-- Monitor wall inside security room
	for i = 0, 2 do
		local monitor = AssetFactory.createPart({
			Name = "Monitor" .. i,
			Size = Vector3.new(3, 2, 0.2),
			Position = Vector3.new(55 - 4 + i * 4, 4, -52),
			Color = Color3.fromRGB(20, 20, 25),
			Material = Enum.Material.SmoothPlastic,
			Parent = securityModel,
		})
		local screen = AssetFactory.createPart({
			Name = "Screen",
			Size = Vector3.new(2.6, 1.6, 0.05),
			CFrame = monitor.CFrame * CFrame.new(0, 0, -0.15),
			Color = Color3.fromRGB(30, 80, 120),
			Material = Enum.Material.Neon,
			CanCollide = false,
			Parent = securityModel,
		})
	end

	-- Global CCTV network
	local cctvFolder = Instance.new("Folder")
	cctvFolder.Name = "CCTVCameras"
	cctvFolder.Parent = systems

	local cameraPositions = {
		{ pos = Vector3.new(0, 18, 40), look = Vector3.new(0, 0, 0) },
		{ pos = Vector3.new(55, 14, -45), look = Vector3.new(0, 0, 0) },
		{ pos = Vector3.new(-55, 14, 0), look = Vector3.new(-100, 0, 0) },
		{ pos = Vector3.new(100, 14, 100), look = Vector3.new(100, 0, 100) },
		{ pos = Vector3.new(0, 45, -130), look = Vector3.new(0, 35, -130) },
	}

	for i, cam in cameraPositions do
		local model = AssetFactory.createCCTVCamera(cam.pos, cam.look, cctvFolder)
		local part = model:FindFirstChild("Camera") or model.PrimaryPart
		if part then
			CollectionService:AddTag(part, Constants.Tags.CCTVCamera)
		end
	end
end

--- Builds the entire city map.
--- @return Folder
function MapBuilder.buildAll(): Folder
	local mapFolder = Workspace:FindFirstChild("Map")
	if not mapFolder then
		mapFolder = Instance.new("Folder")
		mapFolder.Name = "Map"
		mapFolder.Parent = Workspace
	end

	-- Clear existing content
	for _, child in mapFolder:GetChildren() do
		child:Destroy()
	end

	-- Remove old GameSystems if present
	local oldSystems = Workspace:FindFirstChild("GameSystems")
	if oldSystems then
		oldSystems:Destroy()
	end

	MapBuilder.buildBaseplate(mapFolder)

	local modulesFolder = Instance.new("Folder")
	modulesFolder.Name = "Modules"
	modulesFolder.Parent = mapFolder

	for _, def in DistrictDefinitions.getAll() do
		MapBuilder.buildDistrict(def, modulesFolder)
	end

	MapBuilder.buildRoads(mapFolder)
	MapBuilder.buildGameSystems(Workspace)

	return mapFolder
end

return MapBuilder
