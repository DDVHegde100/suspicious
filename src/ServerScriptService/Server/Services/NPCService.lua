--[[
	NPCService — patrol behavior for guard NPCs.
]]

local CollectionService = game:GetService("CollectionService")
local Constants = require(game.ReplicatedStorage.Shared.Constants)

local NPCService = {
	Name = "NPCService",
	_patrolThreads = {},
}

--- Starts patrol loop for a guard model.
--- @param guard Model
function NPCService:_startPatrol(guard: Model)
	local primary = guard.PrimaryPart or guard:FindFirstChild("Torso") :: BasePart?
	if not primary then
		return
	end

	local spawnPos = guard:GetAttribute("SpawnPosition") or primary.Position
	local radius = guard:GetAttribute("PatrolRadius") or 15
	local angle = 0

	local thread = task.spawn(function()
		while guard.Parent do
			angle += 0.02
			local offset = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
			local target = spawnPos + offset
			local current = primary.Position
			local direction = (target - current) * Vector3.new(1, 0, 1)
			if direction.Magnitude > 0.5 then
				primary.CFrame = CFrame.lookAt(
					current + direction.Unit * 0.08,
					current + direction.Unit
				)
			end
			task.wait(0.03)
		end
	end)

	table.insert(self._patrolThreads, thread)
end

--- Initializes all tagged NPC guards.
function NPCService:Init() end

function NPCService:Start()
	task.wait(2) -- Wait for map build
	for _, guard in CollectionService:GetTagged(Constants.Tags.NPCGuard) do
		if guard:IsA("Model") then
			self:_startPatrol(guard)
		end
	end

	CollectionService:GetInstanceAddedSignal(Constants.Tags.NPCGuard):Connect(function(guard)
		if guard:IsA("Model") then
			self:_startPatrol(guard)
		end
	end)
end

return NPCService
