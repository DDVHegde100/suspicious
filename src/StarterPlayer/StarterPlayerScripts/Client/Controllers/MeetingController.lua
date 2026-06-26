--[[
	MeetingController — client-side meeting UI and vote handling.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteRegistry = require(ReplicatedStorage.Shared.Network.RemoteRegistry)

local MeetingController = {}

function MeetingController:Init() end

function MeetingController:Start()
	RemoteRegistry.get("MeetingCalled").OnClientEvent:Connect(function(data)
		self:_showMeetingUI(data)
	end)

	RemoteRegistry.get("MeetingResults").OnClientEvent:Connect(function(result)
		self:_showResults(result)
	end)

	RemoteRegistry.get("AccusationResult").OnClientEvent:Connect(function(result)
		self:_showAccusationResult(result)
	end)
end

function MeetingController:_showMeetingUI(data: { any })
	local player = game.Players.LocalPlayer
	local gui = player.PlayerGui:FindFirstChild("SuspiciousHUD")
	if not gui then return end

	local overlay = Instance.new("Frame")
	overlay.Name = "MeetingOverlay"
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	overlay.BackgroundTransparency = 0.5
	overlay.Parent = gui

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0, 500, 0, 80)
	label.Position = UDim2.new(0.5, -250, 0.3, 0)
	label.BackgroundTransparency = 0.2
	label.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 24
	label.Text = "🚨 EMERGENCY MEETING\nCalled by Player " .. tostring(data.CallerId)
	label.Parent = overlay

	task.delay(data.Duration or 60, function()
		if overlay.Parent then
			label.Text = "🗳️ VOTING TIME — Click a player to vote"
		end
	end)

	task.delay((data.Duration or 60) + (data.VotingDuration or 30), function()
		overlay:Destroy()
	end)
end

function MeetingController:_showResults(result: { any })
	local player = game.Players.LocalPlayer
	local gui = player.PlayerGui:FindFirstChild("SuspiciousHUD")
	if not gui then return end

	local toast = Instance.new("TextLabel")
	toast.Size = UDim2.new(0, 400, 0, 50)
	toast.Position = UDim2.new(0.5, -200, 0.5, 0)
	toast.BackgroundTransparency = 0.2
	toast.BackgroundColor3 = result.WasAgent and Color3.fromRGB(40, 80, 40) or Color3.fromRGB(80, 40, 40)
	toast.TextColor3 = Color3.fromRGB(255, 255, 255)
	toast.Font = Enum.Font.GothamBold
	toast.TextSize = 18

	if result.EjectedPlayerId then
		toast.Text = result.WasAgent
			and "✅ Agent ejected!"
			or "❌ Innocent ejected..."
	else
		toast.Text = "No one was ejected (tie/skip)"
	end
	toast.Parent = gui

	task.delay(5, function()
		toast:Destroy()
	end)
end

function MeetingController:_showAccusationResult(result: { any })
	local player = game.Players.LocalPlayer
	local gui = player.PlayerGui:FindFirstChild("SuspiciousHUD")
	if not gui then return end

	local toast = Instance.new("TextLabel")
	toast.Size = UDim2.new(0, 400, 0, 40)
	toast.Position = UDim2.new(0.5, -200, 0.4, 0)
	toast.BackgroundTransparency = 0.2
	toast.BackgroundColor3 = result.Success and Color3.fromRGB(40, 80, 40) or Color3.fromRGB(80, 40, 40)
	toast.TextColor3 = Color3.fromRGB(255, 255, 255)
	toast.Font = Enum.Font.GothamBold
	toast.TextSize = 16
	toast.Text = result.Success and "Correct accusation!" or "Wrong accusation!"
	toast.Parent = gui

	task.delay(4, function()
		toast:Destroy()
	end)
end

return MeetingController
