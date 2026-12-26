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
local React = require(parent4.React)
local withStyle = require(core.Style.withStyle)
local GenericTextLabel = require(parent3.Core.Text.GenericTextLabel.GenericTextLabel)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local IconSize = require(parent2.ImageSet.Enum.IconSize)
local getIconSize = require(parent2.ImageSet.getIconSize)
local Images = require(parent2.ImageSet.Images)
local UIBloxConfig = require(parent3.UIBloxConfig)

local CellTailDescription = Roact.PureComponent:extend("CellTailDescription")

CellTailDescription.validateProps = t.strictInterface({
	text = t.optional(t.string),
	textColor = t.optional(validateColorInfo),
	textFont = t.optional(t.union(validateFontInfo, validateTypographyInfo)),
	renderTextOverride = t.optional(t.callback),
	showArrow = t.optional(t.boolean),
	infoIcon = t.optional(t.string),
	testId = t.optional(t.string),
})

CellTailDescription.defaultProps = {
	showArrow = false,
	infoIcon = nil,
	testId = "--uiblox-cell-tail-description",
}

function CellTailDescription:init()
	function self.getDescription(text, colorStyle, fontStyle, layoutOrder, callback)
		local description

		if text then
			if callback then
				description = callback()
			end

			if not description then
				description = Roact.createElement(GenericTextLabel, {
					LayoutOrder = layoutOrder,
					AutomaticSize = Enum.AutomaticSize.XY,
					Text = text,
					colorStyle = colorStyle,
					fontStyle = fontStyle,
					BackgroundTransparency = 1,
				})
			end
		end

		return description
	end
end

function CellTailDescription:render()
	local text = self.props.text
	local renderTextOverride = self.props.renderTextOverride
	local showArrow = self.props.showArrow
	local hasInfoIcon = self.props.infoIcon ~= nil

	if not text and not showArrow and not hasInfoIcon then
		return nil
	end

	return withStyle(function(p)
		local textColor = self.props.textColor or p.Theme.TextDefault
		local textFont = self.props.textFont or p.Font.Body

		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.XY,
			[React.Tag] = if self.props.testId then `data-testid={self.props.testId}` else nil,
		}, {
			ListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
			Description = self.getDescription(text, textColor, textFont, 1, renderTextOverride),
			RightArrow = showArrow and Roact.createElement(ImageSetComponent.Label, {
				LayoutOrder = 2,
				Size = if UIBloxConfig.enableScalingForSomeEdpIcons
					then UDim2.fromOffset(getIconSize(IconSize.Small, p), getIconSize(IconSize.Small, p))
					else UDim2.fromOffset(getIconSize(IconSize.Small), getIconSize(IconSize.Small)),
				BackgroundTransparency = 1,
				Image = Images["icons/navigation/pushRight_small"],
				ImageColor3 = p.Theme.TextEmphasis.Color,
				ImageTransparency = p.Theme.TextEmphasis.Transparency,
			}) or nil,
			InfoIcon = hasInfoIcon and Roact.createElement(ImageSetComponent.Label, {
				LayoutOrder = 2,
				Size = if UIBloxConfig.enableScalingForSomeEdpIcons
					then UDim2.fromOffset(getIconSize(IconSize.Small, p), getIconSize(IconSize.Small, p))
					else UDim2.fromOffset(getIconSize(IconSize.Small), getIconSize(IconSize.Small)),
				Image = self.props.infoIcon,
				ImageColor3 = p.Theme.IconEmphasis.Color,
				ImageTransparency = p.Theme.IconEmphasis.Transparency,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
			}) or nil,
		})
	end)
end

return CellTailDescription