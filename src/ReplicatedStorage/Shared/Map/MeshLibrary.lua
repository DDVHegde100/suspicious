--[[
	MeshLibrary — Roblox catalog mesh/asset IDs for environment and cosmetics.
	Fallback to composed parts if LoadAsset fails (Studio offline, invalid id, etc.).
]]

local InsertService = game:GetService("InsertService")

local MeshLibrary = {}

-- Environment mesh asset IDs (Roblox catalog — swap if any fail to load)
MeshLibrary.Ids = {
	TreeCanopy = 7430080595,
	StreetLamp = 731893898,
	Bench = 731898724,
	TrashCan = 731900977,
	FlowerPot = 731902011,
}

-- Accessory / cosmetic catalog asset IDs (classic free Roblox items)
MeshLibrary.Cosmetics = {
	hat_detective = 607702162,      -- Roblox Baseball Cap
	hat_fedora = 15180682,          -- Fedora
	hat_crown = 1363026494,         -- Crown of Fruity Pebbles (fun MVP crown)
	hair_slick = 48474313,            -- Brown Charmer Hair
	hair_neon = 451221329,          -- Blue Anime Hair
	jacket_trench = 0,              -- procedural fallback
	backpack_camera = 1180433869,   -- Adventure Backpack
	backpack_briefcase = 0,
}

--- Attempts to load a mesh model from an asset id.
--- @param assetId number
--- @param parent Instance?
--- @return Model?
function MeshLibrary.tryLoadModel(assetId: number, parent: Instance?): Model?
	if assetId == 0 then
		return nil
	end
	local ok, result = pcall(function()
		local asset = InsertService:LoadAsset(assetId)
		local model = asset:FindFirstChildOfClass("Model") or asset:FindFirstChildOfClass("Accessory")
		if model then
			model = model:Clone()
			model.Parent = parent
			asset:Destroy()
			return model
		end
		asset:Destroy()
		return nil
	end)
	if ok then
		return result
	end
	return nil
end

--- Applies a FileMesh to a part if meshId is valid.
--- @param part Part
--- @param meshId number
--- @param scale Vector3?
function MeshLibrary.applyMesh(part: Part, meshId: number, scale: Vector3?)
	local mesh = part:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = "rbxassetid://" .. meshId
	mesh.Scale = scale or Vector3.new(1, 1, 1)
	mesh.Parent = part
end

return MeshLibrary
