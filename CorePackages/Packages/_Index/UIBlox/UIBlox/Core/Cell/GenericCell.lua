local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local Cryo = require(parent4.Cryo)
local t = require(parent4.t)

local GenericTextLabel = require(parent2.Text.GenericTextLabel.GenericTextLabel)
local Interactable = require(parent2.Control.Interactable)
local validateColorInfo = require(parent3.Core.Style.Validator.validateColorInfo)
local validateFontInfo = require(parent3.Core.Style.Validator.validateFontInfo)

local GenericCell = Roact.PureComponent:extend("GenericCell")

GenericCell.validateProps = t.strictInterface({
	onActivated = t.optional(t.callback),

	isSelected = t.optional(t.boolean),

	isDisabled = t.optional(t.boolean),

	onStateChanged = t.callback,

	titleText = t.optional(t.string),

	subtitleText = t.optional(t.string),

	renderRightContent = t.optional(t.callback),

	rightContentWidth = t.optional(t.number),

	renderLeftContent = t.optional(t.callback),

	leftContentWidth = t.optional(t.number),

	colorStyle = validateColorInfo,
	textStyle = t.optional(validateColorInfo),

	fontStyle = t.optional(validateFontInfo),

	subtitleTextStyle = t.optional(validateColorInfo),

	subtitleFontStyle = t.optional(validateFontInfo),

	dividerStyle = t.table,

	controlRef = t.optional(t.table),
	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	SelectionImageObject = t.optional(t.table),
})

GenericCell.defaultProps = {
	rightContentWidth = 0,
	leftContentWidth = 0,
	isDisabled = false,
}

function GenericCell:render()
	assert(self.validateProps(self.props))

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
	}, {
		Interactable = Roact.createElement(Interactable, {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = self.props.colorStyle.Color,
			BackgroundTransparency = self.props.colorStyle.Transparency,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			[Roact.Event.Activated] = not self.props.isDisabled and self.props.onActivated,
			[Roact.Ref] = self.props.controlRef,
			NextSelectionUp = self.props.NextSelectionUp,
			NextSelectionDown = self.props.NextSelectionDown,
			NextSelectionLeft = self.props.NextSelectionLeft,
			NextSelectionRight = self.props.NextSelectionRight,
			SelectionImageObject = self.props.SelectionImageObject,
			isDisabled = self.props.isDisabled,
			onStateChanged = self.props.onStateChanged,
		}, {
			Contents = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				LayoutOrder = 1,
			}, {
				UIPadding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 24),
					PaddingRight = UDim.new(0, 24),
					PaddingTop = UDim.new(0, 12),
					PaddingBottom = UDim.new(0, 12),
				}),
				UIListLayout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				Frame = Roact.createElement("Frame", {
					Size = UDim2.new(1, -self.props.rightContentWidth - self.props.leftContentWidth, 1, 0),
					BackgroundTransparency = 1,
					LayoutOrder = 2,
				}, {
					UIListLayout = Roact.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Vertical,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					TitleText = self.props.titleText and Roact.createElement(GenericTextLabel, {
						Size = UDim2.new(1, 0, 1, 0),
						colorStyle = self.props.textStyle,
						fontStyle = self.props.fontStyle,
						Text = self.props.titleText,
						LayoutOrder = 1,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
					SubTitleText = self.props.subtitleText and Roact.createElement(GenericTextLabel, {
						Size = UDim2.new(1, 0, 1, 0),
						colorStyle = self.props.subtitleTextStyle,
						fontStyle = self.props.subtitleFontStyle,
						Text = self.props.subtitleText,
						LayoutOrder = 2,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
				}),
				RightContent = self.props.renderRightContent and self.props.renderRightContent(),
				LeftContent = self.props.renderLeftContent and self.props.renderLeftContent(),
			}),
			Divider = Roact.createElement("Frame", {
				Size = UDim2.new(1, -24, 0, 1),
				Position = UDim2.new(0, 24, 1, -1),
				BorderSizePixel = 0,
				BackgroundColor3 = self.props.dividerStyle.Color,
				BackgroundTransparency = self.props.dividerStyle.Transparency,
			}),
		}),
	})
end

return Roact.forwardRef(function(p, controlRef)
	return Roact.createElement(
		GenericCell,
		Cryo.Dictionary.join(p, { controlRef = controlRef })
	)
end)