local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local withStyle = require(parent4.Core.Style.withStyle)

local GetTextSize = require(parent4.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent4.Core.Text.GetFontFromFontStyle)

local IconSize = require(parent3.ImageSet.Enum.IconSize)
local getIconSize = require(parent3.ImageSet.getIconSize)
local Images = require(parent3.ImageSet.Images)

local core = parent4.Core
local Interactable = require(core.Control.Interactable)
local GenericTextLabel = require(core.Text.GenericTextLabel.GenericTextLabel)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)

local iconsnavigationpushRight_small = Images["icons/navigation/pushRight_small"]

local CarouselHeader = Roact.PureComponent:extend("CarouselHeader")

CarouselHeader.validateProps = t.strictInterface({
	headerText = t.optional(t.string),

	onSeeAll = t.optional(t.callback),

	carouselMargin = t.optional(t.number),

	layoutOrder = t.optional(t.number),
})

CarouselHeader.defaultProps = {
	headerText = "",
	carouselMargin = 0,
}

function CarouselHeader:render()
	local headerText = self.props.headerText
	local onSeeAll = self.props.onSeeAll

	local layoutOrder = self.props.layoutOrder
	local carouselMargin = self.props.carouselMargin

	return withStyle(function(p)
		local header1 = p.Font.Header1
		local baseSize = p.Font.BaseSize
		local product = header1.RelativeSize * baseSize
		local font = GetFontFromFontStyle(header1)

		local textSize = GetTextSize(headerText, product, font, Vector2.new(10000, 10000))

		local udim = UDim2.fromOffset(textSize.X + 4 + getIconSize(IconSize.Small), textSize.Y)

		return Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, textSize.Y),
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
		}, {
			CarouselHeaderButton = Roact.createElement(Interactable, {
				Position = UDim2.fromOffset(carouselMargin, 0),
				Size = udim,
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				[Roact.Event.Activated] = onSeeAll,
				onStateChanged = function() end,
			}, {
				Layout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 4),
				}),
				HeaderText = Roact.createElement(GenericTextLabel, {
					Text = headerText,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					LayoutOrder = 1,
					fontStyle = header1,
					colorStyle = p.Theme.TextEmphasis,
				}),
				SeeAllArrow = onSeeAll and Roact.createElement(ImageSetComponent.Label, {
					Size = UDim2.fromOffset(getIconSize(IconSize.Small), getIconSize(IconSize.Small)),
					BackgroundTransparency = 1,
					Image = iconsnavigationpushRight_small,
					ImageColor3 = p.Theme.TextEmphasis.Color,
					ImageTransparency = p.Theme.TextEmphasis.Transparency,
					LayoutOrder = 2,
				}) or nil,
			}),
		})
	end)
end

return CarouselHeader