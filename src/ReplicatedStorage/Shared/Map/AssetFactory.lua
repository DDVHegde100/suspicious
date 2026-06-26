--[[
	AssetFactory — creates styled, production-quality map props from Parts.
	Used by MapBuilder to assemble districts without external mesh dependencies.
]]

local AssetFactory = {}

local Palette = require(script.Parent.ColorPalette)
local PropDetail = require(script.Parent.PropDetail)
local MeshLibrary = require(script.Parent.MeshLibrary)

export type PartProps = {
	Name: string?,
	Size: Vector3?,
	Position: Vector3?,
	CFrame: CFrame?,
	Color: Color3?,
	Material: Enum.Material?,
	Transparency: number?,
	CanCollide: boolean?,
	Anchored: boolean?,
	Shape: Enum.PartType?,
	Parent: Instance?,
}

--- Creates a configured Part instance.
--- @param props PartProps
--- @return Part
function AssetFactory.createPart(props: PartProps): Part
	local part = Instance.new("Part")
	part.Name = props.Name or "Part"
	part.Size = props.Size or Vector3.new(4, 1, 4)
	part.Anchored = if props.Anchored ~= nil then props.Anchored else true
	part.CanCollide = if props.CanCollide ~= nil then props.CanCollide else true
	part.Material = props.Material or Enum.Material.SmoothPlastic
	part.Color = props.Color or Color3.fromRGB(163, 162, 165)
	part.Transparency = props.Transparency or 0

	if props.CFrame then
		part.CFrame = props.CFrame
	elseif props.Position then
		part.CFrame = CFrame.new(props.Position)
	end

	if props.Shape then
		part.Shape = props.Shape
	end

	if props.Parent then
		part.Parent = props.Parent
	end

	return part
end

--- Creates a Model wrapper with PrimaryPart set.
--- @param name string
--- @param primary Part
--- @param parent Instance?
--- @return Model
function AssetFactory.createModel(name: string, primary: Part, parent: Instance?): Model
	local model = Instance.new("Model")
	model.Name = name
	primary.Parent = model
	model.PrimaryPart = primary
	if parent then
		model.Parent = parent
	end
	return model
end

--- Creates a street lamp with ornate detail and warm light.
--- @param position Vector3
--- @param parent Instance
--- @return Model
function AssetFactory.createStreetLamp(position: Vector3, parent: Instance): Model
	local loaded = MeshLibrary.tryLoadModel(MeshLibrary.Ids.StreetLamp, parent)
	if loaded then
		if loaded.PrimaryPart then
			loaded:PivotTo(CFrame.new(position + Vector3.new(0, 4, 0)))
		end
		PropDetail.addLight(loaded:FindFirstChildWhichIsA("BasePart") or loaded.PrimaryPart :: BasePart, Palette.NeonWarm, 24, 1.8)
		return loaded
	end

	local base = AssetFactory.createPart({
		Name = "LampBase",
		Size = Vector3.new(0.9, 7.5, 0.9),
		Position = position + Vector3.new(0, 3.75, 0),
		Color = Palette.Slate700,
		Material = Enum.Material.Metal,
	})
	local arm = AssetFactory.createPart({
		Name = "LampArm",
		Size = Vector3.new(2.2, 0.35, 0.35),
		CFrame = base.CFrame * CFrame.new(0.8, 3.5, 0),
		Color = Palette.Slate700,
		Material = Enum.Material.Metal,
	})
	local head = AssetFactory.createPart({
		Name = "LampHead",
		Size = Vector3.new(1.8, 0.55, 1.1),
		CFrame = arm.CFrame * CFrame.new(1.1, 0.2, 0),
		Color = Palette.NeonWarm,
		Material = Enum.Material.Neon,
		CanCollide = false,
	})
	PropDetail.addLight(head, Palette.NeonWarm, 26, 2)
	PropDetail.addBaseTrim(base.CFrame, 0.7, parent)

	local model = AssetFactory.createModel("StreetLamp", base, parent)
	arm.Parent = model
	head.Parent = model
	return model
end

--- Creates a detailed stylized tree.
--- @param position Vector3
--- @param parent Instance
--- @return Model
function AssetFactory.createTree(position: Vector3, parent: Instance): Model
	local trunk = AssetFactory.createPart({
		Name = "Trunk",
		Size = Vector3.new(1.4, 6.5, 1.4),
		Position = position + Vector3.new(0, 3.25, 0),
		Color = Palette.Wood,
		Material = Enum.Material.Wood,
	})
	MeshLibrary.applyMesh(trunk, 7430071019, Vector3.new(1.2, 6, 1.2))

	local model = AssetFactory.createModel("Tree", trunk, parent)
	for i = 1, 3 do
		local foliage = AssetFactory.createPart({
			Name = "Foliage" .. i,
			Size = Vector3.new(5.5, 5.5, 5.5),
			Position = position + Vector3.new((i - 2) * 1.2, 8 + i * 0.5, (i - 2) * 0.8),
			Color = i == 2 and Palette.Grass or Palette.GrassDark,
			Material = Enum.Material.Grass,
			Shape = Enum.PartType.Ball,
			CanCollide = false,
			Parent = model,
		})
	end
	return model
end

--- Creates a park bench.
--- @param position Vector3
--- @param rotation number
--- @param parent Instance
--- @return Model
function AssetFactory.createBench(position: Vector3, rotation: number, parent: Instance): Model
	local cf = CFrame.new(position) * CFrame.Angles(0, rotation, 0)
	local seat = AssetFactory.createPart({
		Name = "Seat",
		Size = Vector3.new(5, 0.4, 1.8),
		CFrame = cf * CFrame.new(0, 1.2, 0),
		Color = Color3.fromRGB(110, 65, 35),
		Material = Enum.Material.Wood,
	})
	for _, x in { -2, 2 } do
		AssetFactory.createPart({
			Name = "Leg",
			Size = Vector3.new(0.4, 1.2, 1.6),
			CFrame = cf * CFrame.new(x, 0.6, 0),
			Color = Color3.fromRGB(50, 50, 55),
			Material = Enum.Material.Metal,
			Parent = seat,
		})
	end
	local back = AssetFactory.createPart({
		Name = "Backrest",
		Size = Vector3.new(5, 1.5, 0.3),
		CFrame = cf * CFrame.new(0, 2.1, -0.75),
		Color = Color3.fromRGB(110, 65, 35),
		Material = Enum.Material.Wood,
	})
	local model = AssetFactory.createModel("Bench", seat, parent)
	back.Parent = model
	return model
end

--- Creates a fountain with water particles.
--- @param position Vector3
--- @param parent Instance
--- @return Model
function AssetFactory.createFountain(position: Vector3, parent: Instance): Model
	local basin = AssetFactory.createPart({
		Name = "Basin",
		Size = Vector3.new(10, 1.5, 10),
		Position = position + Vector3.new(0, 0.75, 0),
		Color = Color3.fromRGB(180, 185, 195),
		Material = Enum.Material.Marble,
		Shape = Enum.PartType.Cylinder,
	})
	basin.CFrame = CFrame.new(position + Vector3.new(0, 0.75, 0)) * CFrame.Angles(0, 0, math.rad(90))

	local pillar = AssetFactory.createPart({
		Name = "Pillar",
		Size = Vector3.new(1.5, 4, 1.5),
		Position = position + Vector3.new(0, 2.5, 0),
		Color = Color3.fromRGB(200, 205, 215),
		Material = Enum.Material.Marble,
	})

	local water = AssetFactory.createPart({
		Name = "Water",
		Size = Vector3.new(8, 0.3, 8),
		Position = position + Vector3.new(0, 1.2, 0),
		Color = Color3.fromRGB(60, 140, 200),
		Material = Enum.Material.Glass,
		Transparency = 0.4,
		CanCollide = false,
	})

	local particles = Instance.new("ParticleEmitter")
	particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particles.Color = ColorSequence.new(Color3.fromRGB(120, 200, 255))
	particles.Size = NumberSequence.new(0.3, 0)
	particles.Lifetime = NumberRange.new(0.8, 1.4)
	particles.Rate = 20
	particles.Speed = NumberRange.new(3, 6)
	particles.SpreadAngle = Vector2.new(30, 30)
	particles.Parent = pillar

	local model = AssetFactory.createModel("Fountain", basin, parent)
	pillar.Parent = model
	basin:SetAttribute("SideActivityId", "dance_fountain")
	water.Parent = model
	PropDetail.addPrompt(basin, "Dance", "Fountain")
	return model
end

--- Creates a vending machine interactable.
--- @param position Vector3
--- @param rotation number
--- @param parent Instance
--- @return Model
function AssetFactory.createVendingMachine(position: Vector3, rotation: number, parent: Instance): Model
	local cf = CFrame.new(position) * CFrame.Angles(0, rotation, 0)
	local body = AssetFactory.createPart({
		Name = "VendingMachine",
		Size = Vector3.new(2.5, 5.5, 2),
		CFrame = cf * CFrame.new(0, 2.75, 0),
		Color = Color3.fromRGB(180, 40, 45),
		Material = Enum.Material.SmoothPlastic,
	})
	local glass = AssetFactory.createPart({
		Name = "Glass",
		Size = Vector3.new(2.2, 3, 0.15),
		CFrame = cf * CFrame.new(0, 3.2, -1),
		Color = Color3.fromRGB(150, 200, 255),
		Material = Enum.Material.Glass,
		Transparency = 0.5,
		CanCollide = false,
	})
	body:SetAttribute("SideActivityId", "vending_snack")
	PropDetail.addPrompt(body, "Buy", "Vending Machine")
	PropDetail.addSign(body, "SNACKS", Enum.NormalId.Front)

	local model = AssetFactory.createModel("VendingMachine", body, parent)
	glass.Parent = model
	return model
end

--- Creates a bell interactable.
--- @param position Vector3
--- @param parent Instance
--- @return Model
function AssetFactory.createBell(position: Vector3, parent: Instance): Model
	local frame = AssetFactory.createPart({
		Name = "Frame",
		Size = Vector3.new(0.5, 6, 0.5),
		Position = position + Vector3.new(0, 3, 0),
		Color = Color3.fromRGB(60, 60, 65),
		Material = Enum.Material.Metal,
	})
	local bell = AssetFactory.createPart({
		Name = "Bell",
		Size = Vector3.new(2, 2, 2),
		Position = position + Vector3.new(0, 5, 0),
		Color = Color3.fromRGB(220, 180, 50),
		Material = Enum.Material.Metal,
		Shape = Enum.PartType.Ball,
	})
	bell:SetAttribute("Interactable", true)
	PropDetail.addPrompt(bell, "Ring", "Bell")

	local model = AssetFactory.createModel("BellTower", frame, parent)
	bell.Parent = model
	return model
end

--- Creates a CCTV camera model.
--- @param position Vector3
--- @param lookAt Vector3
--- @param parent Instance
--- @return Model
function AssetFactory.createCCTVCamera(position: Vector3, lookAt: Vector3, parent: Instance): Model
	local mount = AssetFactory.createPart({
		Name = "Mount",
		Size = Vector3.new(0.8, 0.8, 0.8),
		Position = position,
		Color = Color3.fromRGB(30, 30, 35),
		Material = Enum.Material.Metal,
	})
	local camera = AssetFactory.createPart({
		Name = "Camera",
		Size = Vector3.new(1.2, 0.8, 1.8),
		CFrame = CFrame.lookAt(position + Vector3.new(0, -0.3, 0), lookAt),
		Color = Color3.fromRGB(20, 20, 25),
		Material = Enum.Material.SmoothPlastic,
	})
	local lens = AssetFactory.createPart({
		Name = "Lens",
		Size = Vector3.new(0.5, 0.5, 0.3),
		CFrame = camera.CFrame * CFrame.new(0, 0, -1),
		Color = Color3.fromRGB(0, 180, 255),
		Material = Enum.Material.Neon,
		CanCollide = false,
	})
	local light = Instance.new("SpotLight")
	light.Brightness = 0.3
	light.Range = 35
	light.Angle = 40
	light.Color = Color3.fromRGB(100, 200, 255)
	light.Parent = camera

	local model = AssetFactory.createModel("CCTVCamera", mount, parent)
	camera.Parent = model
	lens.Parent = model
	return model
end

--- Creates a landmark monument.
--- @param position Vector3
--- @param name string
--- @param parent Instance
--- @return Model
function AssetFactory.createLandmark(position: Vector3, name: string, parent: Instance): Model
	local pedestal = AssetFactory.createPart({
		Name = "Pedestal",
		Size = Vector3.new(5, 2, 5),
		Position = position + Vector3.new(0, 1, 0),
		Color = Color3.fromRGB(190, 190, 200),
		Material = Enum.Material.Marble,
	})
	local monument = AssetFactory.createPart({
		Name = name,
		Size = Vector3.new(2.5, 8, 2.5),
		Position = position + Vector3.new(0, 6, 0),
		Color = Color3.fromRGB(140, 140, 155),
		Material = Enum.Material.Marble,
	})
	monument:SetAttribute("SideActivityId", "visit_landmark")
	PropDetail.addPrompt(monument, "Visit", name)

	local model = AssetFactory.createModel(name .. "Landmark", pedestal, parent)
	monument.Parent = model
	return model
end

--- Creates a simple building shell with windows.
--- @param position Vector3
--- @param size Vector3
--- @param color Color3
--- @param name string
--- @param parent Instance
--- @return Model
function AssetFactory.createBuilding(position: Vector3, size: Vector3, color: Color3, name: string, parent: Instance): Model
	local body = AssetFactory.createPart({
		Name = name,
		Size = size,
		Position = position + Vector3.new(0, size.Y / 2, 0),
		Color = color,
		Material = Enum.Material.Concrete,
	})

	-- Window rows
	local windowColor = Color3.fromRGB(150, 200, 230)
	for floor = 1, math.floor(size.Y / 4) do
		for _, xOff in { -size.X / 4, size.X / 4 } do
			for _, zOff in { -size.Z / 2 + 0.2, size.Z / 2 - 0.2 } do
				AssetFactory.createPart({
					Name = "Window",
					Size = Vector3.new(2, 2.5, 0.2),
					CFrame = body.CFrame * CFrame.new(xOff, -size.Y / 2 + floor * 3.5, zOff),
					Color = windowColor,
					Material = Enum.Material.Glass,
					Transparency = 0.4,
					CanCollide = false,
					Parent = body,
				})
			end
		end
	end

	return AssetFactory.createModel(name, body, parent)
end

--- Creates a flower bed interactable.
--- @param position Vector3
--- @param parent Instance
--- @return Model
function AssetFactory.createFlowerBed(position: Vector3, parent: Instance): Model
	local bed = AssetFactory.createPart({
		Name = "FlowerBed",
		Size = Vector3.new(6, 0.8, 3),
		Position = position + Vector3.new(0, 0.4, 0),
		Color = Color3.fromRGB(80, 55, 35),
		Material = Enum.Material.Ground,
	})
	bed:SetAttribute("SideActivityId", "water_flowers")
	PropDetail.addPrompt(bed, "Water", "Flower Bed")

	for i = 1, 5 do
		local flower = AssetFactory.createPart({
			Name = "Flower",
			Size = Vector3.new(0.6, 1.2, 0.6),
			Position = position + Vector3.new(-2 + i, 1.2, 0),
			Color = Color3.fromHSV((i * 0.15) % 1, 0.7, 0.9),
			Material = Enum.Material.Grass,
			CanCollide = false,
			Parent = bed,
		})
		flower.Shape = Enum.PartType.Ball
	end

	return AssetFactory.createModel("FlowerBed", bed, parent)
end

--- Creates litter pickup prop.
--- @param position Vector3
--- @param parent Instance
--- @return Part
function AssetFactory.createLitter(position: Vector3, parent: Instance): Part
	local litter = AssetFactory.createPart({
		Name = "Litter",
		Size = Vector3.new(0.8, 0.3, 0.8),
		Position = position + Vector3.new(0, 0.15, 0),
		Color = Color3.fromRGB(200, 180, 50),
		Material = Enum.Material.SmoothPlastic,
	})
	litter:SetAttribute("SideActivityId", "collect_litter")
	PropDetail.addPrompt(litter, "Pick Up", "Litter")
	litter.Parent = parent
	return litter
end

--- Creates a recycle bin.
--- @param position Vector3
--- @param parent Instance
--- @return Model
function AssetFactory.createRecycleBin(position: Vector3, parent: Instance): Model
	local bin = AssetFactory.createPart({
		Name = "RecycleBin",
		Size = Vector3.new(1.5, 3, 1.5),
		Position = position + Vector3.new(0, 1.5, 0),
		Color = Color3.fromRGB(40, 120, 60),
		Material = Enum.Material.SmoothPlastic,
	})
	bin:SetAttribute("SideActivityId", "recycle_bottle")
	return AssetFactory.createModel("RecycleBin", bin, parent)
end

--- Creates a mailbox.
--- @param position Vector3
--- @param parent Instance
--- @return Model
function AssetFactory.createMailbox(position: Vector3, parent: Instance): Model
	local box = AssetFactory.createPart({
		Name = "Mailbox",
		Size = Vector3.new(1.2, 2.5, 1),
		Position = position + Vector3.new(0, 1.25, 0),
		Color = Color3.fromRGB(40, 80, 160),
		Material = Enum.Material.Metal,
	})
	box:SetAttribute("SideActivityId", "deliver_mail")
	PropDetail.addPrompt(box, "Deliver", "Mailbox")
	return AssetFactory.createModel("Mailbox", box, parent)
end

--- Creates duck feeding spot at pond.
--- @param position Vector3
--- @param parent Instance
--- @return Model
function AssetFactory.createDuckPond(position: Vector3, parent: Instance): Model
	local pond = AssetFactory.createPart({
		Name = "DuckFeeding",
		Size = Vector3.new(16, 0.5, 12),
		Position = position + Vector3.new(0, 0.25, 0),
		Color = Color3.fromRGB(50, 130, 190),
		Material = Enum.Material.Glass,
		Transparency = 0.35,
	})
	pond:SetAttribute("SideActivityId", "feed_ducks")
	PropDetail.addPrompt(pond, "Feed", "Ducks")

	local dock = AssetFactory.createPart({
		Name = "Dock",
		Size = Vector3.new(4, 0.5, 3),
		Position = position + Vector3.new(0, 0.5, 7),
		Color = Color3.fromRGB(100, 65, 35),
		Material = Enum.Material.Wood,
	})

	local model = AssetFactory.createModel("DuckPond", pond, parent)
	dock.Parent = model
	return model
end

--- Creates an NPC guard model with patrol path attribute.
--- @param position Vector3
--- @param patrolRadius number
--- @param parent Instance
--- @return Model
function AssetFactory.createNPCGuard(position: Vector3, patrolRadius: number, parent: Instance): Model
	local torso = AssetFactory.createPart({
		Name = "Torso",
		Size = Vector3.new(2, 2.5, 1),
		Position = position + Vector3.new(0, 3, 0),
		Color = Color3.fromRGB(40, 60, 100),
		Material = Enum.Material.SmoothPlastic,
	})
	local head = AssetFactory.createPart({
		Name = "Head",
		Size = Vector3.new(1.4, 1.4, 1.4),
		Position = position + Vector3.new(0, 4.8, 0),
		Color = Color3.fromRGB(220, 190, 160),
		Material = Enum.Material.SmoothPlastic,
		Shape = Enum.PartType.Ball,
	})
	local hat = AssetFactory.createPart({
		Name = "Cap",
		Size = Vector3.new(1.6, 0.4, 1.6),
		Position = position + Vector3.new(0, 5.5, 0),
		Color = Color3.fromRGB(30, 30, 35),
		Material = Enum.Material.Fabric,
	})

	local model = AssetFactory.createModel("NPCGuard", torso, parent)
	head.Parent = model
	hat.Parent = model
	model:SetAttribute("PatrolRadius", patrolRadius)
	model:SetAttribute("SpawnPosition", position)
	return model
end

--- Creates asphalt road segment.
--- @param position Vector3
--- @param size Vector3
--- @param parent Instance
--- @return Part
function AssetFactory.createRoad(position: Vector3, size: Vector3, parent: Instance): Part
	local road = AssetFactory.createPart({
		Name = "Road",
		Size = size,
		Position = position + Vector3.new(0, 0.05, 0),
		Color = Color3.fromRGB(50, 50, 55),
		Material = Enum.Material.Asphalt,
	})
	road.Parent = parent
	return road
end

--- Creates invisible district zone trigger.
--- @param position Vector3
--- @param size Vector3
--- @param districtName string
--- @param parent Instance
--- @return Part
function AssetFactory.createDistrictZone(position: Vector3, size: Vector3, districtName: string, parent: Instance): Part
	local zone = AssetFactory.createPart({
		Name = "DistrictZone",
		Size = size,
		Position = position + Vector3.new(0, size.Y / 2, 0),
		Color = Color3.fromRGB(100, 150, 255),
		Material = Enum.Material.ForceField,
		Transparency = 0.95,
		CanCollide = false,
	})
	zone:SetAttribute("DistrictName", districtName)
	zone.Parent = parent
	return zone
end

--- Creates a spawn point marker.
--- @param position Vector3
--- @param parent Instance
--- @return Part
function AssetFactory.createSpawnPoint(position: Vector3, parent: Instance): Part
	local spawn = AssetFactory.createPart({
		Name = "SpawnPoint",
		Size = Vector3.new(4, 0.2, 4),
		Position = position + Vector3.new(0, 0.1, 0),
		Color = Color3.fromRGB(80, 200, 120),
		Material = Enum.Material.Neon,
		Transparency = 0.7,
		CanCollide = false,
	})
	spawn.Parent = parent
	return spawn
end

return AssetFactory
