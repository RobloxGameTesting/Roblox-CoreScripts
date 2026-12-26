local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local core = parent3.Core
local parent4 = parent3.Parent

local t = require(parent4.t)
local validateColorInfo = require(core.Style.Validator.validateColorInfo)
local validateFontInfo = require(core.Style.Validator.validateFontInfo)
local validateTypographyInfo = require(core.Style.Validator.validateTypographyInfo)

local Roact = require(parent4.Roact)
local withStyle = require(core.Style.withStyle)
local GenericTextLabel = require(parent3.Core.Text.GenericTextLabel.GenericTextLabel)

local CellHeadDetail = Roact.PureComponent:extend("CellHeadDetail")

CellHeadDetail.validateProps = t.strictInterface({
	labelText = t.string,
	labelTextColor = t.optional(validateColorInfo),
	labelTextFont = t.optional(t.union(validateFontInfo, validateTypographyInfo)),

	subLabelText = t.optional(t.string),
	subLabelTextColor = t.optional(validateColorInfo),
	subLabelTextFont = t.optional(t.union(validateFontInfo, validateTypographyInfo)),
	openTypeFeatures = t.optional(t.string),
})

function CellHeadDetail:render()
	return withStyle(function(p)
		local labelText = self.props.labelText
		local labelTextColor = self.props.labelTextColor or p.Theme.TextEmphasis
		local labelTextFont = self.props.labelTextFont or p.Font.Header2

		local subLabelText = self.props.subLabelText
		local subLabelTextColor = self.props.subLabelTextColor or p.Theme.TextDefault
		local subLabelTextFont = self.props.subLabelTextFont or p.Font.CaptionBody

		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.XY,
		}, {
			ListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
			}),
			Label = Roact.createElement(GenericTextLabel, {
				LayoutOrder = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
				Text = labelText,
				colorStyle = labelTextColor,
				fontStyle = labelTextFont,
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			SubLabel = subLabelText and Roact.createElement(GenericTextLabel, {
				LayoutOrder = 2,
				AutomaticSize = Enum.AutomaticSize.XY,
				Text = subLabelText,
				colorStyle = subLabelTextColor,
				fontStyle = subLabelTextFont,
				openTypeFeatures = self.props.openTypeFeatures,
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left,
			}) or nil,
		})
	end)
end

return CellHeadDetail