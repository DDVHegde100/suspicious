--[[
	PropDetail — micro-detail helpers for premium map prop styling.
]]

local Palette = require(script.Parent.ColorPalette)

local PropDetail = {}

--- Adds a ProximityPrompt for server-authoritative interaction.
--- @param part BasePart
--- @param actionText string
--- @param objectText string
--- @return ProximityPrompt
function PropDetail.addPrompt(part: BasePart, actionText: string, objectText: string): ProximityPrompt
	local existing = part:FindFirstChildOfClass("ProximityPrompt")
	if existing then
		return existing
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = actionText
	prompt.ObjectText = objectText
	prompt.MaxActivationDistance = 10
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Default
	prompt.Parent = part
	return prompt
end

--- Adds a subtle PointLight.
--- @param part BasePart
--- @param color Color3
--- @param range number
--- @param brightness number
function PropDetail.addLight(part: BasePart, color: Color3, range: number, brightness: number)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = brightness
	light.Parent = part
end

--- Adds trim ring around base of a prop.
--- @param cf CFrame
--- @param radius number
--- @param parent Instance
function PropDetail.addBaseTrim(cf: CFrame, radius: number, parent: Instance)
	local trim = Instance.new("Part")
	trim.Name = "BaseTrim"
	trim.Size = Vector3.new(radius * 2, 0.15, radius * 2)
	trim.CFrame = cf * CFrame.new(0, 0.08, 0)
	trim.Color = Palette.Slate700
	trim.Material = Enum.Material.Metal
	trim.Anchored = true
	trim.CanCollide = false
	trim.Parent = parent
end

--- Creates a surface sign on a part face.
--- @param host BasePart
--- @param text string
--- @param face Enum.NormalId
function PropDetail.addSign(host: BasePart, text: string, face: Enum.NormalId)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.Parent = host

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundColor3 = Palette.Slate800
	label.BackgroundTransparency = 0.15
	label.Text = text
	label.TextColor3 = Palette.AmberSoft
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = label

	local stroke = Instance.new("UIStroke")
	stroke.Color = Palette.Amber
	stroke.Thickness = 2
	stroke.Parent = label
end

--- Paver tile for plaza/paths.
--- @param position Vector3
--- @param size Vector3
--- @param parent Instance
--- @return Part
function PropDetail.createPaver(position: Vector3, size: Vector3, parent: Instance): Part
	local tile = Instance.new("Part")
	tile.Name = "Paver"
	tile.Size = size
	tile.Position = position
	tile.Anchored = true
	tile.Material = Enum.Material.Slate
	tile.Color = Palette.Stone
	tile.TopSurface = Enum.SurfaceType.Smooth
	tile.Parent = parent

	-- subtle bevel illusion
	local seam = Instance.new("Part")
	seam.Size = Vector3.new(size.X - 0.15, 0.05, size.Z - 0.15)
	seam.CFrame = tile.CFrame * CFrame.new(0, size.Y / 2 + 0.02, 0)
	seam.Anchored = true
	seam.CanCollide = false
	seam.Material = Enum.Material.Concrete
	seam.Color = Palette.Concrete
	seam.Parent = parent

	return tile
end

--- Curbs along road edge.
--- @param cf CFrame
--- @param length number
--- @param parent Instance
function PropDetail.createCurb(cf: CFrame, length: number, parent: Instance)
	local curb = Instance.new("Part")
	curb.Name = "Curb"
	curb.Size = Vector3.new(0.6, 0.35, length)
	curb.CFrame = cf
	curb.Anchored = true
	curb.Material = Enum.Material.Concrete
	curb.Color = Palette.Concrete
	curb.Parent = parent
end

return PropDetail
