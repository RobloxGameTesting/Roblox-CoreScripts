local CoreGui = game:GetService("CoreGui")

local StatsUtils = require(CoreGui.RobloxGui.Modules.Stats.StatsUtils)
local BarGraph = require(CoreGui.RobloxGui.Modules.Stats.BarGraph)

local StatsAnnotatedGraph = {}
StatsAnnotatedGraph.__index = StatsAnnotatedGraph

function StatsAnnotatedGraph.new(statType, isMaximized)
	local self = {}
	setmetatable(self, StatsAnnotatedGraph)

	self._statType = statType
	self._statMaxName = StatsUtils.StatMaxNames[statType]
	self._isMaximized = isMaximized

	self._values = {}

	self._average = 0

	self._target = 0

	self._axisMax = 0

	self._frame = Instance.new("Frame")
	self._frame.Name = "PS_AnnotatedGraph"
	self._frame.BackgroundTransparency = 1
	self._frame.ZIndex = StatsUtils.GraphZIndex

	self._topLabel = Instance.new("TextLabel")
	self._topLabel.Name = "PS_TopAxisLabel"
	self._topLabel.Parent = self._frame
	self._topLabel.TextXAlignment = Enum.TextXAlignment.Left
	self._topLabel.TextYAlignment = Enum.TextYAlignment.Top
	self._topLabel.FontSize = StatsUtils.PanelGraphFontSize

	self._bottomLabel = Instance.new("TextLabel")
	self._bottomLabel.Name = "PS_BottomAxisLabel"
	self._bottomLabel.Parent = self._frame
	self._bottomLabel.TextXAlignment = Enum.TextXAlignment.Left
	self._bottomLabel.TextYAlignment = Enum.TextYAlignment.Bottom
	self._bottomLabel.FontSize = StatsUtils.PanelGraphFontSize

	self._graph = BarGraph.new(isMaximized)

	StatsUtils.StyleTextWidget(self._topLabel)
	StatsUtils.StyleTextWidget(self._bottomLabel)

	self:_layoutElements()

	return self
end

function StatsAnnotatedGraph:SetZIndex(zIndex)
	self._frame.ZIndex = zIndex
	self._topLabel.ZIndex = zIndex
	self._bottomLabel.ZIndex = zIndex
	self._graph:SetZIndex(zIndex)
end

function StatsAnnotatedGraph:_layoutElements()
	local xOffset

	if self._isMaximized then
		xOffset = 30

		self._topLabel.Visible = true
		self._bottomLabel.Visible = true
	else
		xOffset = 0

		self._topLabel.Visible = false
		self._bottomLabel.Visible = false
	end

	local udim = UDim2.new(0, 10, 0, 10)
	local udim_2 = UDim2.new(1, -(20 + xOffset), 1, -20)

	local udim_3 = UDim2.new(1, -(10 + xOffset), 0, 10)
	local udim_4 = UDim2.new(0, xOffset, 0.333, -20)
	local udim_5 = UDim2.new(1, -(10 + xOffset), 0.666, 10)
	local udim_6 = UDim2.new(0, xOffset, 0.333, -20)

	self._topLabel.Size = udim_4
	self._topLabel.Position = udim_3
	self._bottomLabel.Size = udim_6
	self._bottomLabel.Position = udim_5

	self._graph:PlaceInParent(self._frame, udim_2, udim)
end

function StatsAnnotatedGraph:PlaceInParent(parent, size, position)
	self._frame.Position = position
	self._frame.Size = size
	self._frame.Parent = parent
end

function StatsAnnotatedGraph:_getTarget()
	if self._performanceStats == nil then
		return 0
	end

	local performanceStat = self._performanceStats:FindFirstChild(self._statMaxName)
	if performanceStat == nil then
		return 0
	end

	return performanceStat:GetValue()
end

function StatsAnnotatedGraph:_render()
	self._graph:SetAxisMax(self._axisMax)
	self._graph:SetValues(self._values)

	self._graph:SetAverage(self._average)
	self._graph:SetTarget(self._target)
	self._graph:Render()

	self._topLabel.Text = string.format("%.2f", self._axisMax)
	self._bottomLabel.Text = string.format("%.2f", 0)
end

function StatsAnnotatedGraph:_calculateAxisMax()
	local v = self._target * 2
	local recursiveGetOrderOfMagnitude = self:_recursiveGetOrderOfMagnitude(1, v)
	local rounded = math.floor(0.5 + v / recursiveGetOrderOfMagnitude)
	self._axisMax = rounded * recursiveGetOrderOfMagnitude
end

function StatsAnnotatedGraph:SetStatsAggregator(aggregator)
	if self._aggregator then
		self._aggregator:RemoveListener(self._listenerId)
		self._listenerId = nil
		self._aggregator = nil
	end

	self._aggregator = aggregator

	self:_refreshVisibility()
end

function StatsAnnotatedGraph:_stopListening()
	if self._aggregator == nil then
		return
	end

	if self._listenerId == nil then
		return
	end

	self._aggregator:RemoveListener(self._listenerId)
	self._listenerId = nil
end

function StatsAnnotatedGraph:_startListening()
	if self._aggregator == nil then
		return
	end

	if self._listenerId ~= nil then
		return
	end

	self._listenerId = self._aggregator:AddListener(function()
		self:_updateValuesAndRender()
	end)
end

function StatsAnnotatedGraph:_shouldBeVisible()
	if StatsUtils.PerformanceStatsShouldBeVisible() then
		return self._frame.Visible
	end
	return false
end

function StatsAnnotatedGraph:SetVisible(visible)
	self._frame.Visible = visible
	self:_refreshVisibility()
end

function StatsAnnotatedGraph:_refreshVisibility()
	if self:_shouldBeVisible() then
		self:_startListening()
		self:_updateValuesAndRender()
	else
		self:_stopListening()
	end
end

function StatsAnnotatedGraph:OnPerformanceStatsShouldBeVisibleChanged()
	self:_refreshVisibility()
end

function StatsAnnotatedGraph:_recursiveGetOrderOfMagnitude(p, p2)
	if p > p2 then
		return self:_recursiveGetOrderOfMagnitude(p / 10, p2)
	end

	if p2 <= p * 10 then
		return p
	end

	return self:_recursiveGetOrderOfMagnitude(p * 10, p2)
end

function StatsAnnotatedGraph:_updateValuesAndRender()
	self._values = {}
	self._average = 0
	self._target = 0
	if self._aggregator ~= nil then
		self._values = self._aggregator:GetValues()
		self._average = self._aggregator:GetAverage()
		self._target = self._aggregator:GetTarget()
	end

	self:_calculateAxisMax()
	self:_render()
end

return StatsAnnotatedGraph