--[[
	Client entry point — initializes all client controllers.
]]

local Controllers = script.Parent.Controllers

local function initController(moduleScript: ModuleScript)
	local controller = require(moduleScript)
	if controller.Init then
		controller:Init()
	end
	if controller.Start then
		task.spawn(function()
			controller:Start()
		end)
	end
end

for _, moduleScript in Controllers:GetChildren() do
	if moduleScript:IsA("ModuleScript") then
		initController(moduleScript)
	end
end

print("[Suspicious] Client initialized.")
