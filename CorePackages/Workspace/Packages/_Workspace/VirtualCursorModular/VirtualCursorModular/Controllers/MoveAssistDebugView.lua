local VirtualCursorModular = script:FindFirstAncestor("VirtualCursorModular")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local MoveAssistController = require(VirtualCursorModular.Controllers.MoveAssistController)

local m = Enum.KeyCode.M

local color = Color3.fromRGB(0, 200, 255)
local color2 = Color3.fromRGB(40, 230, 100)
local white = Color3.fromRGB(255, 255, 255)
local color3 = Color3.fromRGB(0, 200, 255)
local color4 = Color3.fromRGB(40, 230, 100)
local color5 = Color3.fromRGB(110, 110, 110)
local color6 = Color3.fromRGB(120, 90, 0)
local color7 = Color3.fromRGB(255, 220, 0)

local MoveAssistDebugView = {}
MoveAssistDebugView.__index = MoveAssistDebugView

local function makeOutline(name: string, color: Color3, parent)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Visible = false
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = 2
	uiStroke.Parent = frame
	frame.Parent = parent
	return { rect = frame, stroke = uiStroke }
end

local function makeRay(name: string, backgroundColor: Color3, parent) -- 2 equivalent calls inferred from this helper
	local frame = Instance.new("Frame")
	frame.Name = name

	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Size = UDim2.fromOffset(80, 2)
	frame.BackgroundColor3 = backgroundColor
	frame.BorderSizePixel = 0
	frame.Visible = false
	frame.Parent = parent
	return frame
end

local function makeCandidateVisual(parent)
	local outline = makeOutline("CandidateRect", color5, parent)

	local aimDot = Instance.new("Frame")
	aimDot.Name = "AimDot"
	aimDot.AnchorPoint = Vector2.new(0.5, 0.5)
	aimDot.Size = UDim2.fromOffset(8, 8)
	aimDot.BorderSizePixel = 0
	aimDot.Visible = false
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(1, 0)
	uiCorner.Parent = aimDot
	aimDot.Parent = parent

	return { rect = outline.rect, stroke = outline.stroke, aimDot = aimDot }
end

function MoveAssistDebugView.new()
	local moveAssistDebug = Instance.new("ScreenGui")
	moveAssistDebug.Name = "MoveAssistDebug"
	moveAssistDebug.IgnoreGuiInset = true
	moveAssistDebug.DisplayOrder = 100_000
	moveAssistDebug.ResetOnSpawn = false
	moveAssistDebug.Enabled = false

	local outline = makeOutline("AssistRadius", color, moveAssistDebug)
	local rect = outline.rect
	rect.AnchorPoint = Vector2.new(0.5, 0.5)
	rect.Visible = true
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(1, 0)
	uiCorner.Parent = rect

	local ray = makeRay("InputRay", white, moveAssistDebug) -- inferred equivalent call
	local ray2 = makeRay("FinalRay", color3, moveAssistDebug) -- inferred equivalent call

	local statsPanel = Instance.new("TextLabel")
	statsPanel.Name = "StatsPanel"
	statsPanel.Position = UDim2.fromOffset(12, 12)
	statsPanel.Size = UDim2.fromOffset(260, 228)
	statsPanel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	statsPanel.BackgroundTransparency = 0.4
	statsPanel.TextColor3 = Color3.fromRGB(255, 255, 255)
	statsPanel.TextXAlignment = Enum.TextXAlignment.Left
	statsPanel.TextYAlignment = Enum.TextYAlignment.Top
	statsPanel.Font = Enum.Font.Code
	statsPanel.TextSize = 14
	statsPanel.Text = ""
	statsPanel.Parent = moveAssistDebug

	moveAssistDebug.Parent = CoreGui

	local self = setmetatable({
		_container = moveAssistDebug,
		_radius = rect,
		_inputRay = ray,
		_finalRay = ray2,
		_label = statsPanel,
		_candidateVisuals = {},
		_mode = 0,
		_toggleConnection = nil,
	}, MoveAssistDebugView)

	self._toggleConnection = UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == m then
			self:cycleMode()
		end
	end)

	return self
end

function MoveAssistDebugView:cycleMode()
	self._mode = (self._mode + 1) % 3
end

function MoveAssistDebugView:_getCandidateVisual(count: number)
	local candidateVisual = self._candidateVisuals[count]
	if candidateVisual then
		return candidateVisual
	end
	local candidateVisual2 = makeCandidateVisual(self._container)
	self._candidateVisuals[count] = candidateVisual2
	return candidateVisual2
end

local function positionRay(ray, vector2: Vector2, dir: Vector2) -- 2 equivalent calls inferred from this helper
	if dir.Magnitude < 0.001 then
		ray.Visible = false
		return
	end
	local unit = dir.Unit

	local vector = vector2 + unit * 40
	ray.Position = UDim2.fromOffset(vector.X, vector.Y)
	ray.Rotation = math.deg(math.atan2(unit.Y, unit.X))
	ray.Visible = true
end

local function candidateColor(candidate, influence: number): Color3 -- 1 equivalent call inferred from this helper
	if candidate.state == "committed" then
		return color2
	elseif candidate.state == "scored" then
		local alpha = if influence > 0 then math.clamp(candidate.influence / influence, 0, 1) else 0
		return color6:Lerp(color7, alpha)
	end
	return color5
end

local function fmt(p: number): string -- 14 equivalent calls inferred from this helper
	return string.format("%.2f", p)
end

function MoveAssistDebugView:update(data, vector2: Vector2)
	if self._mode == 0 or not data then
		self._container.Enabled = false
		return
	end
	self._container.Enabled = true
	self._label.Visible = self._mode == 1

	local vector = data.cursorPosition - vector2

	local v = data.radius * 2
	self._radius.Size = UDim2.fromOffset(v, v)
	self._radius.Position = UDim2.fromOffset(vector.X, vector.Y)

	local influence = 0
	for _, candidate in data.candidates do
		if influence < candidate.influence then
			influence = candidate.influence
		end
	end

	local count = 0
	for _, candidate in data.candidates do
		count += 1
		local candidateVisual = self:_getCandidateVisual(count)
		local candidateColor2 = candidateColor(candidate, influence) -- inferred equivalent call
		local vector_2 = candidate.position - vector2
		candidateVisual.rect.Position = UDim2.fromOffset(vector_2.X, vector_2.Y)
		candidateVisual.rect.Size = UDim2.fromOffset(candidate.size.X, candidate.size.Y)
		candidateVisual.rect.Visible = true
		candidateVisual.stroke.Color = candidateColor2

		local aimPoint = candidate.aimPoint
		if aimPoint and candidate.state ~= "skipped" then
			local vector_3 = aimPoint - vector2
			candidateVisual.aimDot.Position = UDim2.fromOffset(vector_3.X, vector_3.Y)
			candidateVisual.aimDot.BackgroundColor3 = candidateColor2
			candidateVisual.aimDot.Visible = true
		else
			candidateVisual.aimDot.Visible = false
		end
	end
	for i = count + 1, #self._candidateVisuals do
		self._candidateVisuals[i].rect.Visible = false
		self._candidateVisuals[i].aimDot.Visible = false
	end

	positionRay(self._inputRay, vector, data.inputDir) -- inferred equivalent call
	positionRay(self._finalRay, vector, data.finalDir) -- inferred equivalent call

	self._finalRay.BackgroundColor3 = if data.active then color4 else color3

	local committed = data.committed

	local vector_2 = (data.finalDir - data.inputDir) * data.inputMagnitude
	local v2 = math.deg(math.acos(math.clamp(data.inputDir:Dot(data.finalDir), -1, 1)))
	self._label.Text = string.format(
		"MoveAssist: %s\nmoveDir: (%s, %s)  mag %s\nbend: (%s, %s)  %s deg\ncommitted: %s\ninfluence: %s\nconfidence: %s (str %s)\ninputFollow: %s\narrival: %s\nintent: %s\nmasterGain: %s\nassistStrength: %s\ncandidates: %d",
		data.active and "ACTIVE" or "idle",
		fmt(data.finalDir.X), -- inferred equivalent call
		fmt(data.finalDir.Y), -- inferred equivalent call
		fmt(data.inputMagnitude), -- inferred equivalent call
		fmt(vector_2.X), -- inferred equivalent call
		fmt(vector_2.Y), -- inferred equivalent call
		fmt(v2), -- inferred equivalent call
		if committed then committed.Name else "-",
		fmt(data.bestInfluence), -- inferred equivalent call
		fmt(data.confidence), -- inferred equivalent call
		fmt(data.confidenceStrength), -- inferred equivalent call
		fmt(data.inputFollowStrength), -- inferred equivalent call
		fmt(data.arrivalFactor), -- inferred equivalent call
		fmt(data.intentFactor), -- inferred equivalent call
		fmt(data.masterGain), -- inferred equivalent call
		fmt(data.assistStrength), -- inferred equivalent call
		count
	)
end

function MoveAssistDebugView:Destroy()
	local toggleConnection = self._toggleConnection
	if toggleConnection then
		toggleConnection:Disconnect()
		self._toggleConnection = nil
	end
	self._container:Destroy()
end

return MoveAssistDebugView