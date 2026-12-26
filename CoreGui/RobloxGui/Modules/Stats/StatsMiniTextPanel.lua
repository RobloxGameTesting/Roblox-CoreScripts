local udim = UDim2.new(0, 10, 0.15, 0)
local udim_2 = UDim2.new(1, -20, 0.4, 0)
local udim_3 = UDim2.new(0, 10, 0.55, 0)
local udim_4 = UDim2.new(1, -20, 0.3, 0)

local CoreGui = game:GetService("CoreGui")

local StatsUtils = require(CoreGui.RobloxGui.Modules.Stats.StatsUtils)
local StatsAggregator = require(CoreGui.RobloxGui.Modules.Stats.StatsAggregator)

local StatsMiniTextPanel = {}
StatsMiniTextPanel.__index = StatsMiniTextPanel

function StatsMiniTextPanel.new(statType)
	local self = {}
	setmetatable(self, StatsMiniTextPanel)

	self._statType = statType

	self._frame = Instance.new("Frame")
	self._frame.Name = "StatsMiniTextPanelClass"

	self._frame.BackgroundTransparency = 1
	self._frame.ZIndex = StatsUtils.TextZIndex

	self._titleLabel = Instance.new("TextLabel")
	self._titleLabel.Name = "TitleLabel"
	self._valueLabel = Instance.new("TextLabel")
	self._valueLabel.Name = "ValueLabel"

	StatsUtils.StyleTextWidget(self._titleLabel)
	StatsUtils.StyleTextWidget(self._valueLabel)

	self._titleLabel.FontSize = StatsUtils.MiniPanelTitleFontSize
	self._titleLabel.Text = self:_getTitle()
	self._titleLabel.Parent = self._frame
	self._titleLabel.Size = udim_2
	self._titleLabel.Position = udim
	self._titleLabel.TextXAlignment = Enum.TextXAlignment.Left

	self._valueLabel.FontSize = StatsUtils.MiniPanelValueFontSize
	self._valueLabel.Text = "0"
	self._valueLabel.Parent = self._frame
	self._valueLabel.Size = udim_4
	self._valueLabel.Position = udim_3
	self._valueLabel.TextXAlignment = Enum.TextXAlignment.Left

	return self
end

function StatsMiniTextPanel:SetZIndex(zIndex)
	self._frame.ZIndex = zIndex
	self._titleLabel.ZIndex = zIndex
	self.ZIndex = zIndex
end

function StatsMiniTextPanel:_getTitle()
	return StatsUtils.TypeToShortName[self._statType]
end

function StatsMiniTextPanel:PlaceInParent(parent, size, position)
	self._frame.Position = position
	self._frame.Size = size
	self._frame.Parent = parent
end

function StatsMiniTextPanel:SetStatsAggregator(aggregator)
	if self._aggregator then
		self._aggregator:RemoveListener(self._listenerId)
		self._listenerId = nil
		self._aggregator = nil
	end

	self._aggregator = aggregator

	self:_refreshVisibility()
end

function StatsMiniTextPanel:SetVisible(visible)
	self.frame.Visible = visible
	self:_refreshVisibility()
end

function StatsMiniTextPanel:_shouldBeVisible()
	if StatsUtils.PerformanceStatsShouldBeVisible() then
		return self._frame.Visible
	end
	return false
end

function StatsMiniTextPanel:_refreshVisibility()
	if self:_shouldBeVisible() then
		self:_startListening()
		self:_updateFromAggregator()
	else
		self:_stopListening()
	end
end

function StatsMiniTextPanel:_stopListening()
	if self._aggregator == nil then
		return
	end

	if self._listenerId == nil then
		return
	end

	self._aggregator:RemoveListener(self._listenerId)
	self._listenerId = nil
end

function StatsMiniTextPanel:_startListening()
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

function StatsMiniTextPanel:OnPerformanceStatsShouldBeVisibleChanged()
	self:_refreshVisibility()
end

function StatsMiniTextPanel:_updateFromAggregator()
	local latestValue = if self._aggregator ~= nil then self._aggregator:GetLatestValue() else 0

	self._valueLabel.Text = StatsUtils.FormatTypedValue(latestValue, self._statType)
end

return StatsMiniTextPanel