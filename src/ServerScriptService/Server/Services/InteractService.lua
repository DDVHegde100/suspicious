--[[
	InteractService — wires ProximityPrompts to missions, side activities, and feedback.
]]

local CollectionService = game:GetService("CollectionService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local SideActivityConfig = require(game.ReplicatedStorage.Shared.Config.SideActivityConfig)
local ServiceLoader = require(script.Parent.Parent.ServiceLoader)

local InteractService = {
	Name = "InteractService",
	Dependencies = { "MissionService", "SideActivityService", "ProgressionService" },
}

--- Resolves mission tag from a part's tags or name.
--- @param part Instance
--- @return string?
function InteractService:_getMissionTag(part: Instance): string?
	if CollectionService:HasTag(part, Constants.Tags.Bell) then return Constants.Tags.Bell end
	if CollectionService:HasTag(part, Constants.Tags.VendingMachine) then return Constants.Tags.VendingMachine end
	if CollectionService:HasTag(part, Constants.Tags.Landmark) then return Constants.Tags.Landmark end
	if CollectionService:HasTag(part, Constants.Tags.Fountain) then return Constants.Tags.Fountain end
	if CollectionService:HasTag(part, Constants.Tags.Bench) then return Constants.Tags.Bench end
	if part.Name == "FlowerBed" or part:GetAttribute("SideActivityId") == "water_flowers" then return "FlowerBed" end
	if part.Name == "Litter" then return "Litter" end
	return nil
end

--- Handles a player interacting with a part.
--- @param player Player
--- @param part BasePart
function InteractService:HandleInteract(player: Player, part: BasePart)
	local sideActivityId = part:GetAttribute("SideActivityId")
	if sideActivityId then
		local sideService = ServiceLoader.get("SideActivityService") :: any
		sideService:CompleteActivity(player, sideActivityId)
	end

	local missionService = ServiceLoader.get("MissionService") :: any
	local tag = self:_getMissionTag(part)

	if CollectionService:HasTag(part, Constants.Tags.Bell) then
		missionService:ReportAction(player.UserId, "Interact", { Tag = Constants.Tags.Bell })
	elseif CollectionService:HasTag(part, Constants.Tags.VendingMachine) then
		missionService:ReportAction(player.UserId, "Interact", { Tag = Constants.Tags.VendingMachine })
	elseif CollectionService:HasTag(part, Constants.Tags.Landmark) then
		missionService:ReportAction(player.UserId, "TouchMultiple", { Tag = Constants.Tags.Landmark })
	elseif tag == "Litter" then
		missionService:ReportAction(player.UserId, "CollectTagged", { Tag = "Litter" })
		if part.Parent then
			part:Destroy() -- picked up
		end
	elseif tag == "FlowerBed" then
		missionService:ReportAction(player.UserId, "InteractTagged", { Tag = "FlowerBed" })
	end
end

--- Connects a ProximityPrompt on a part.
--- @param part BasePart
function InteractService:ConnectPrompt(part: BasePart)
	local prompt = part:FindFirstChildOfClass("ProximityPrompt")
	if not prompt then
		return
	end
	if prompt:GetAttribute("_Connected") then
		return
	end
	prompt:SetAttribute("_Connected", true)
	prompt.Triggered:Connect(function(player)
		self:HandleInteract(player, part)
	end)
end

--- Scans all interactable-tagged parts and connects prompts.
function InteractService:ConnectAllPrompts()
	for _, part in CollectionService:GetTagged(Constants.Tags.Interactable) do
		if part:IsA("BasePart") then
			self:ConnectPrompt(part)
		end
	end
	for _, tag in { Constants.Tags.Bell, Constants.Tags.VendingMachine, Constants.Tags.Landmark, Constants.Tags.Bench, Constants.Tags.Fountain } do
		for _, part in CollectionService:GetTagged(tag) do
			if part:IsA("BasePart") then
				self:ConnectPrompt(part)
			end
		end
	end

	-- Connect any ProximityPrompt under the map (props attach prompts directly)
	local map = workspace:FindFirstChild("Map")
	if map then
		for _, desc in map:GetDescendants() do
			if desc:IsA("ProximityPrompt") and desc.Parent and desc.Parent:IsA("BasePart") then
				self:ConnectPrompt(desc.Parent :: BasePart)
			end
		end
	end

	CollectionService:GetInstanceAddedSignal(Constants.Tags.Interactable):Connect(function(part)
		if part:IsA("BasePart") then
			task.defer(function()
				self:ConnectPrompt(part)
			end)
		end
	end)
end

function InteractService:Init() end

function InteractService:Start()
	task.delay(3, function()
		self:ConnectAllPrompts()
	end)
end

return InteractService
