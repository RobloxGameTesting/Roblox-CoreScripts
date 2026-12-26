local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local StatsUtils = require(CoreGui.RobloxGui.Modules.Stats.StatsUtils)
local StatsAggregator = require(CoreGui.RobloxGui.Modules.Stats.StatsAggregator)
local DecoratedValueLabel = require(CoreGui.RobloxGui.Modules.Stats.DecoratedValueLabel)

local textPanelTopMarginPix = StatsUtils.TextPanelTopMarginPix
local udim = UDim2.new(
	0,
	StatsUtils.TextPanelLeftMarginPix,
	0,
	textPanelTopMarginPix
)
textPanelTopMarginPix += StatsUtils.TextPanelTitleHeightY
local udim_2 = UDim2.new(
	0,
	StatsUtils.TextPanelLeftMarginPix,
	0,
	textPanelTopMarginPix
)
textPanelTopMarginPix += StatsUtils.TextPanelLegendItemHeightY
local udim_3 = UDim2.new(
	0,
	StatsUtils.TextPanelLeftMarginPix,
	0,
	textPanelTopMarginPix
)
textPanelTopMarginPix += StatsUtils.TextPanelLegendItemHeightY
local udim_4 = UDim2.new(
	0,
	StatsUtils.TextPanelLeftMarginPix,
	0,
	textPanelTopMarginPix
)

local udim_5 = UDim2.new(
	1,
	-StatsUtils.TextPanelLeftMarginPix * 2,
	0,
	StatsUtils.TextPanelTitleHeightY
)
local udim_6 = UDim2.new(
	1,
	-StatsUtils.TextPanelLeftMarginPix * 2,
	0,
	StatsUtils.TextPanelLegendItemHeightY
)

local StatsTextPanel = {}
StatsTextPanel.__index = StatsTextPanel

function StatsTextPanel.new(statType)
	local self = {}
	setmetatable(self, StatsTextPanel)

	self._statType = statType

	self._frame = Instance.new("Frame")
	self._frame.BackgroundTransparency = 1
	self._frame.ZIndex = StatsUtils.TextZIndex

	self._titleLabel = Instance.new("TextLabel")

	StatsUtils.StyleTextWidget(self._titleLabel)

	self._titleLabel.FontSize = StatsUtils.PanelTitleFontSize
	self._titleLabel.Text = self:_getTitle()

	self._titleLabel.Parent = self._frame
	self._titleLabel.Size = udim_5
	self._titleLabel.Position = udim
	self._titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	self._titleLabel.TextYAlignment = Enum.TextYAlignment.Top

	self:_addCurrentValueWidget()

	self:_addTargetValueWidget()

	self:_addAverageValueWidget()

	return self
end

function StatsTextPanel:_getTarget()
	if self._performanceStats == nil then
		return 0
	end

	local performanceStat = self._performanceStats:FindFirstChild(self._statMaxName)
	if performanceStat == nil then
		return 0
	end

	return performanceStat:GetValue()
end

function StatsTextPanel:_addCurrentValueWidget()
	self._currentValueWidget = DecoratedValueLabel.new(self._statType, "Current")

	self._currentValueWidget:PlaceInParent(self._frame, udim_6, udim_2)

	local decorationFrame = self._currentValueWidget:GetDecorationFrame()
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Position = UDim2.new(
		0.5,
		-StatsUtils.OvalKeySize / 2,
		0.5,
		-StatsUtils.OvalKeySize / 2
	)
	imageLabel.Size = UDim2.new(
		0,
		StatsUtils.OvalKeySize,
		0,
		StatsUtils.OvalKeySize
	)

	imageLabel.Parent = decorationFrame
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxasset://textures/ui/PerformanceStats/OvalKey.png"
	imageLabel.BorderSizePixel = 0
	self._currentValueDecoration = imageLabel
end

function StatsTextPanel:_addTargetValueWidget()
	self._targetValueWidget = DecoratedValueLabel.new(self._statType, "Target")

	self._targetValueWidget:PlaceInParent(self._frame, udim_6, udim_3)

	local decorationFrame = self._targetValueWidget:GetDecorationFrame()
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Position = UDim2.new(
		0.5,
		-StatsUtils.TargetKeyWidth / 2,
		0.5,
		-StatsUtils.TargetKeyHeight / 2
	)
	imageLabel.Size = UDim2.new(
		0,
		StatsUtils.TargetKeyWidth,
		0,
		StatsUtils.TargetKeyHeight
	)

	imageLabel.Parent = decorationFrame
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxasset://textures/ui/PerformanceStats/TargetKey.png"
end

function StatsTextPanel:_addAverageValueWidget()
	self._averageValueWidget = DecoratedValueLabel.new(self._statType, "Average")

	self._averageValueWidget:PlaceInParent(self._frame, udim_6, udim_4)

	local decorationFrame = self._averageValueWidget:GetDecorationFrame()

	local frame = Instance.new("Frame")
	frame.Position = UDim2.new(0, 0, 0.5, -StatsUtils.GraphAverageLineTotalThickness / 2)
	frame.Size = UDim2.new(1, 0, 0, StatsUtils.GraphAverageLineInnerThickness)
	frame.Parent = decorationFrame

	StatsUtils.StyleAverageLine(frame)
end

function StatsTextPanel:_getTitle()
	return StatsUtils.TypeToName[self._statType]
end

function StatsTextPanel:PlaceInParent(parent, size, position)
	self._frame.Position = position
	self._frame.Size = size
	self._frame.Parent = parent
end

function StatsTextPanel:SetStatsAggregator(aggregator)
	if self._aggregator then
		self._aggregator:RemoveListener(self._listenerId)
		self._listenerId = nil
		self._aggregator = nil
	end

	self._aggregator = aggregator

	self:_refreshVisibility()
end

function StatsTextPanel:SetVisible(visible)
	self._frame.Visible = visible
	self:_refreshVisibility()
end

function StatsTextPanel:_shouldBeVisible()
	if StatsUtils.PerformanceStatsShouldBeVisible() then
		return self._frame.Visible
	end
	return false
end

function StatsTextPanel:_refreshVisibility()
	if self:_shouldBeVisible() then
		self:_startListening()
		self:_updateFromAggregator()
	else
		self:_stopListening()
	end
end

function StatsTextPanel:OnPerformanceStatsShouldBeVisibleChanged()
	self:_refreshVisibility()
end

function StatsTextPanel:_stopListening()
	if self._aggregator == nil then
		return
	end

	if self._listenerId == nil then
		return
	end

	self._aggregator:RemoveListener(self._listenerId)
	self._listenerId = nil
end

function StatsTextPanel:_startListening()
	if self._aggregator == nil then
		return
	end

	if self._listenerId ~= nil then
		return
	end

	self._listenerId = self._aggregator:AddListener(function()
		self:_updateFromAggregator()
	end)
end

function StatsTextPanel:_updateFromAggregator()
	local latestValue = 0
	local average = 0
	local target = 0

	if self._aggregator ~= nil then
		latestValue = self._aggregator:GetLatestValue()
		average = self._aggregator:GetAverage()
		target = self._aggregator:GetTarget()
	end

	self._currentValueWidget:SetValue(latestValue)
	self._targetValueWidget:SetValue(target)
	self._averageValueWidget:SetValue(average)

	self._currentValueDecoration.ImageColor3 = StatsUtils.GetColorForValue(latestValue, target)
end

function StatsTextPanel:SetZIndex(zIndex)
	self._frame.ZIndex = zIndex
	self._titleLabel.ZIndex = zIndex
	self._currentValueWidget:SetZIndex(zIndex)
	self._averageValueWidget:SetZIndex(zIndex)
end

return StatsTextPanel