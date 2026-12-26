local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local StatsUtils = require(CoreGui.RobloxGui.Modules.Stats.StatsUtils)

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local DecoratedValueLabel = {}
DecoratedValueLabel.__index = DecoratedValueLabel

function DecoratedValueLabel.new(statType, valueName)
	local self = {}
	setmetatable(self, DecoratedValueLabel)

	self._frame = Instance.new("Frame")
	self._frame.Name = "PS_DecoratedValueLabel"
	self._frame.BackgroundTransparency = 1
	self._valueName = valueName
	self._statType = statType

	self._decorationFrame = Instance.new("Frame")
	self._decorationFrame.Name = "PS_Decoration"
	self._decorationFrame.Parent = self._frame
	self._decorationFrame.Position = UDim2.new(0, 0, 0.5, -StatsUtils.DecorationSize / 2)
	self._decorationFrame.Size = UDim2.new(
		0,
		StatsUtils.DecorationSize,
		0,
		StatsUtils.DecorationSize
	)
	self._decorationFrame.BackgroundTransparency = 1

	self._label = Instance.new("TextLabel")
	self._label.Name = "Label"
	self._label.Parent = self._frame
	self._label.Position = UDim2.new(
		0,
		StatsUtils.DecorationSize + StatsUtils.DecorationMargin,
		0,
		0
	)
	self._label.Size = UDim2.new(
		1,
		-(StatsUtils.DecorationSize + StatsUtils.DecorationMargin),
		1,
		0
	)
	self._label.FontSize = StatsUtils.PanelValueFontSize
	self._label.TextXAlignment = Enum.TextXAlignment.Left
	self._label.TextYAlignment = Enum.TextYAlignment.Center

	StatsUtils.StyleTextWidget(self._label)

	return self
end

function DecoratedValueLabel:SetZIndex(zIndex)
	self._frame.ZIndex = zIndex
	self._decorationFrame.ZIndex = zIndex
	self._label.ZIndex = zIndex
end

function DecoratedValueLabel:PlaceInParent(parent, size, position)
	self._frame.Parent = parent
	self._frame.Size = size
	self._frame.Position = position
end

function DecoratedValueLabel:GetDecorationFrame()
	return self._decorationFrame
end

function DecoratedValueLabel:SetValue(value)
	local formattedTypedValue = StatsUtils.FormatTypedValue(value, self._statType)
	self._label.Text = string.format("%s: %s", self._valueName, formattedTypedValue)
end

return DecoratedValueLabel