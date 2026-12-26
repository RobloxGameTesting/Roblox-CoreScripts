local CoreGui = game:GetService("CoreGui")

local StyleWidgets = require(CoreGui.RobloxGui.Modules.StyleWidgets)
local StatsUtils = require(CoreGui.RobloxGui.Modules.Stats.StatsUtils)
local StatsMiniTextPanel = require(CoreGui.RobloxGui.Modules.Stats.StatsMiniTextPanel)
local StatsAnnotatedGraph = require(CoreGui.RobloxGui.Modules.Stats.StatsAnnotatedGraph)

local udim = UDim2.new(0, 0, 0, 0)
local udim_2 = UDim2.new(0.5, 0, 1, -StyleWidgets.TabSelectionHeight)
local udim_3 = UDim2.new(0.5, 0, 0, 0)
local udim_4 = UDim2.new(0.5, 0, 1, -StyleWidgets.TabSelectionHeight)

local StatsButton = {}
StatsButton.__index = StatsButton

function StatsButton.new(statType)
	local self = {}
	setmetatable(self, StatsButton)

	self._statType = statType
	self._button = Instance.new("TextButton")
	self._button.Name = "PS_Button"
	self._button.Text = ""

	StatsUtils.StyleButton(self._button)

	self._textPanel = StatsMiniTextPanel.new(statType)
	self._textPanel:PlaceInParent(self._button, udim_2, udim)

	self._graph = StatsAnnotatedGraph.new(statType, false)
	self._graph:PlaceInParent(self._button, udim_4, udim_3)

	self._textPanel:SetZIndex(StatsUtils.TextZIndex)
	self._graph:SetZIndex(StatsUtils.GraphZIndex)

	self._tabSelection = StyleWidgets.MakeTabSelectionWidget(self._button)

	self._isSelected = false

	self:_updateTabSelectionState()

	return self
end

function StatsButton:OnPerformanceStatsShouldBeVisibleChanged()
	if self._graph then
		self._graph:OnPerformanceStatsShouldBeVisibleChanged()
	end

	if self._textPanel then
		self._textPanel:OnPerformanceStatsShouldBeVisibleChanged()
	end
end

function StatsButton:SetToggleCallbackFunction(callback)
	self._button.MouseButton1Click:connect(function()
		callback(self._statType)
	end)
end

function StatsButton:SetSizeAndPosition(size, position)
	self._button.Size = size
	self._button.Position = position
end

function StatsButton:SetIsSelected(isSelected)
	self._isSelected = isSelected
	self:_updateTabSelectionState()
end

function StatsButton:_updateTabSelectionState()
	self._tabSelection.Visible = self._isSelected
end

function StatsButton:SetParent(parent)
	self._button.Parent = parent
end

function StatsButton:SetStatsAggregator(statsAggregator)
	self._textPanel:SetStatsAggregator(statsAggregator)
	self._graph:SetStatsAggregator(statsAggregator)
end

return StatsButton