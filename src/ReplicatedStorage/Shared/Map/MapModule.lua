--[[
	MapModule template — attach this script to any modular map piece.
	Designers duplicate MapModule instances in Studio to build districts.

	Required setup in Studio:
	1. Place this Module under Workspace/Map/Modules/
	2. Set attributes on the root Model:
	   - DistrictName (string): e.g. "Park", "Library"
	   - ModuleId (string): unique identifier
	3. Tag child parts with CollectionService tags (see Constants.Tags)
	4. Add SideActivityId attribute to interactable parts
]]

local CollectionService = game:GetService("CollectionService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)

local MapModule = {}

--- Validates that a map module has required attributes and tags.
--- @param model Model
--- @return boolean, string?
function MapModule.validate(model: Model): (boolean, string?)
	if not model:GetAttribute("DistrictName") then
		return false, "Missing DistrictName attribute"
	end
	if not model:GetAttribute("ModuleId") then
		return false, "Missing ModuleId attribute"
	end
	return true, nil
end

--- Registers all tagged parts within a map module.
--- Called automatically when a module is placed in Workspace.
--- @param model Model
function MapModule.register(model: Model)
	local valid, err = MapModule.validate(model)
	if not valid then
		warn("[MapModule] Validation failed for " .. model.Name .. ": " .. err)
		return
	end

	CollectionService:AddTag(model, Constants.Tags.MapModule)

	-- Register district zone if present
	local zone = model:FindFirstChild("DistrictZone")
	if zone and zone:IsA("BasePart") then
		CollectionService:AddTag(zone, Constants.Tags.District)
		zone:SetAttribute("DistrictName", model:GetAttribute("DistrictName"))
	end

	-- Auto-tag known child folders
	local tagMappings = {
		Landmarks = Constants.Tags.Landmark,
		Trees = Constants.Tags.Tree,
		Benches = Constants.Tags.Bench,
		Bells = Constants.Tags.Bell,
		VendingMachines = Constants.Tags.VendingMachine,
		Fountains = Constants.Tags.Fountain,
		Interactables = Constants.Tags.Interactable,
		CCTVCameras = Constants.Tags.CCTVCamera,
		SpawnPoints = Constants.Tags.SpawnPoint,
		NPCs = Constants.Tags.NPCGuard,
	}

	for folderName, tag in tagMappings do
		local folder = model:FindFirstChild(folderName)
		if folder then
			for _, child in folder:GetDescendants() do
				if child:IsA("BasePart") then
					CollectionService:AddTag(child, tag)
				elseif child:IsA("Model") and folderName == "NPCs" then
					CollectionService:AddTag(child, tag)
				end
			end
			-- Tag direct model children in NPCs folder
			if folderName == "NPCs" then
				for _, child in folder:GetChildren() do
					if child:IsA("Model") then
						CollectionService:AddTag(child, tag)
					end
				end
			end
		end
	end

	print("[MapModule] Registered: " .. model.Name .. " (" .. model:GetAttribute("DistrictName") .. ")")
end

return MapModule
