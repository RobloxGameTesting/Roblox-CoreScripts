local CoreGui = game:GetService("CoreGui")

local StatsUtils = require(CoreGui.RobloxGui.Modules.Stats.StatsUtils)

local BarGraph = {}
BarGraph.__index = BarGraph

function BarGraph.new(showExtras)
	local self = {}
	setmetatable(self, BarGraph)

	self._barFrame = Instance.new("Frame")
	self._barFrame.Name = "PS_BarFrame"
	self._barFrame.BackgroundTransparency = 1

	self._lineFrame = Instance.new("Frame")
	self._lineFrame.Name = "PS_LineFrame"
	self._lineFrame.BackgroundTransparency = 1

	self._showExtras = showExtras

	self._values = {}
	self._bars = {}

	self._average = 0

	self._target = 0

	if self._showExtras then
		self:_addGraphTarget()
		self:_addGraphAverage()
	end

	return self
end

function BarGraph:SetZIndex(zIndex)
	self._barFrame.ZIndex = zIndex
	self._lineFrame.ZIndex = zIndex + 1
	if self._showExtras then
		self._targetLine.ZIndex = self._lineFrame.ZIndex
		self._averageLine.ZIndex = self._lineFrame.ZIndex
	end
end

function BarGraph:PlaceInParent(parent, size, position)
	self._barFrame.Position = position
	self._barFrame.Size = size
	self._barFrame.Parent = parent
	self._lineFrame.Position = position
	self._lineFrame.Size = size
	self._lineFrame.Parent = parent
end

function BarGraph:SetAxisMax(axisMax)
	self._axisMax = axisMax
end

function BarGraph:SetValues(values)
	self._values = values
end

function BarGraph:SetAverage(average)
	self._average = average
end

function BarGraph:SetTarget(target)
	self._target = target
	self:_moveGraphTarget()
end

function BarGraph:_updateBarCount(limit)
	local bars = {}
	local len = #self._bars

	for i = 1, len do
		if i <= len then
			table.insert(bars, self._bars[i])
		else
			self._bars[i].Destroy()
		end
	end

	for i = len + 1, limit do
		table.insert(bars, self:_makeNthBar(i))
	end

	self._bars = bars
end

function BarGraph:Render()
	local len = #self._values

	self:_updateBarCount(len)

	for i, value in ipairs(self._values) do
		self:_updateBar(i, value, len)
	end

	if self._showExtras then
		self:_moveGraphAverage()
	end
end

function BarGraph:_addGraphTarget()
	local targetLine = Instance.new("ImageLabel")
	targetLine.Name = "TargetLine"
	targetLine.Size = UDim2.new(1, 0, 0, StatsUtils.GraphTargetLineInnerThickness)

	targetLine.Image = "rbxasset://textures/ui/PerformanceStats/TargetLine.png"
	targetLine.BackgroundTransparency = 1
	targetLine.Parent = self._lineFrame
	targetLine.ZIndex = self._lineFrame.ZIndex
	targetLine.BorderSizePixel = 0

	targetLine.Changed:connect(function()
		self:_updateTargetLineImageSize()
	end)

	self._targetLine = targetLine
	self:_updateTargetLineImageSize()
end

function BarGraph:_updateTargetLineImageSize()
	self._targetLine.ImageRectSize = self._targetLine.AbsoluteSize
end

function BarGraph:_addGraphAverage()
	local averageLine = Instance.new("Frame")
	averageLine.Name = "AverageLine"
	averageLine.Size = UDim2.new(1, 0, 0, StatsUtils.GraphAverageLineInnerThickness)

	averageLine.Parent = self._lineFrame
	averageLine.ZIndex = self._lineFrame.ZIndex

	StatsUtils.StyleAverageLine(averageLine)

	self._averageLine = averageLine
end

function BarGraph:_moveGraphTarget()
	if self._targetLine == nil then
		return
	end
	self._targetLine.Position = UDim2.new(
		0,
		0,
		(self._axisMax - self._target) / self._axisMax,
		-StatsUtils.GraphTargetLineInnerThickness / 2
	)
end

function BarGraph:_moveGraphAverage()
	if self._averageLine == nil then
		return
	end

	local min = math.min(self._average, self._axisMax)

	self._averageLine.Position = UDim2.new(
		0,
		0,
		(self._axisMax - min) / self._axisMax,
		-StatsUtils.GraphAverageLineTotalThickness / 2
	)
end

function BarGraph:_makeNthBar(y)
	local v = y - 1
	local frame = Instance.new("Frame")
	frame.Name = string.format("Bar_%d", v)
	frame.Parent = self._barFrame
	frame.ZIndex = self._barFrame.ZIndex
	frame.BorderSizePixel = 0
	return frame
end

function BarGraph:_updateBar(key: number, value: number, len)
	local bar = self._bars[key]
	local v = key - 1

	local clamped = math.max(0, math.min(value, self._axisMax))

	bar.Position = UDim2.new(
		v / len,
		0,
		(self._axisMax - clamped) / self._axisMax,
		0
	)
	bar.Size = UDim2.new(
		1 / len,
		0,
		clamped / self._axisMax,
		0
	)

	bar.BackgroundColor3 = StatsUtils.GetColorForValue(value, self._target)
end

return BarGraph