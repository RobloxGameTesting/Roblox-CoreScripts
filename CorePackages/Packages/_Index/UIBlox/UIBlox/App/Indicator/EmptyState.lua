local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local Foundation = require(parent4.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Roact = require(parent4.Roact)
local Cryo = require(parent4.Cryo)
local t = require(parent4.t)
local RoactGamepad = require(parent4.RoactGamepad)

local GenericTextLabel = require(parent3.Core.Text.GenericTextLabel.GenericTextLabel)
local GetFontFromFontStyle = require(parent3.Core.Text.GetFontFromFontStyle)
local ImageSetComponent = require(parent3.Core.ImageSet.ImageSetComponent)
local validateImage = require(parent3.Core.ImageSet.Validator.validateImage)
local withStyle = require(parent3.Core.Style.withStyle)
local getPageMargin = require(parent2.Container.getPageMargin)
local IconSize = require(parent2.ImageSet.Enum.IconSize)
local getIconSize = require(parent2.ImageSet.getIconSize)
local Images = require(parent2.ImageSet.Images)

local Button = require(parent2.Button.Button)
local ButtonType = require(parent2.Button.Enum.ButtonType)

local EmptyState = Roact.PureComponent:extend("EmptyState")

EmptyState.validateProps = t.strictInterface({
	text = t.string,

	icon = t.optional(validateImage),
	size = t.optional(t.UDim2),

	position = t.optional(t.UDim2),

	anchorPoint = t.optional(t.Vector2),

	buttonIcon = t.optional(validateImage),

	buttonText = t.optional(t.string),

	buttonType = t.optional(ButtonType.isEnumValue),

	onActivated = t.optional(t.callback),
	frameRef = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	maxSizeTextLabel = t.optional(t.Vector2),
	iconColor = t.optional(t.Color3),
	iconSize = t.optional(t.UDim2),
	titleProps = t.optional(t.strictInterface({ titleText = t.optional(t.string) })),
})

EmptyState.defaultProps = {
	icon = Images["icons/status/oof_xlarge"],
	size = UDim2.fromScale(1, 1),
	position = UDim2.fromScale(0.5, 0.5),
	anchorPoint = Vector2.new(0.5, 0.5),
	buttonIcon = Images["icons/common/refresh"],
	buttonType = ButtonType.Secondary,
	iconSize = UDim2.fromOffset(getIconSize(IconSize.XLarge), getIconSize(IconSize.XLarge)),
}

local function getCorrectedIconValue(buttonIcon) -- 1 equivalent call inferred from this helper
	return if buttonIcon ~= "" then buttonIcon else nil
end

function EmptyState:init()
	self:setState({ absoluteSize = Vector2.new(0, 0) })
	function self.onAbsoluteSizeChange(guiObject)
		self:setState({ absoluteSize = guiObject.AbsoluteSize })
	end

	self.buttonRef = Roact.createRef()
end

function EmptyState:render()
	return withStyle(function(p)
		return Roact.createElement(RoactGamepad.Focusable.Frame, {
			[Roact.Change.AbsoluteSize] = self.onAbsoluteSizeChange,
			Size = self.props.size,
			Position = self.props.position,
			AnchorPoint = self.props.anchorPoint,
			BackgroundTransparency = 1,
			[Roact.Ref] = self.props.frameRef,
			NextSelectionUp = self.props.NextSelectionUp,
			NextSelectionDown = self.props.NextSelectionDown,
			NextSelectionULeft = self.props.NextSelectionLeft,
			NextSelectionRight = self.props.NextSelectionRight,
			defaultChild = self.buttonRef,
		}, {
			Content = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 187),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
			}, {
				UIListLayout = Roact.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				Icon = Roact.createElement(ImageSetComponent.Label, {
					AnchorPoint = Vector2.new(0.5, 0),
					Size = self.props.iconSize,
					LayoutOrder = 1,
					Image = self.props.icon,
					BackgroundTransparency = 1,
					ImageColor3 = self.props.iconColor or p.Theme.IconEmphasis.Color,
					ImageTransparency = p.Theme.IconEmphasis.Transparency,
				}),
				iconTextPadding = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(0, 12),
					BackgroundTransparency = 1,
					LayoutOrder = 2,
				}),
				TitleFrame = if self.props.titleProps and self.props.titleProps.titleText
					then Roact.createElement("Frame", {
						Size = UDim2.fromScale(1, 0),
						Position = UDim2.fromScale(0, 0),
						BackgroundTransparency = 1,
						AutomaticSize = Enum.AutomaticSize.Y,
						BorderSizePixel = 0,
						LayoutOrder = 3,
					}, {
						TitlePadding = Roact.createElement("UIPadding", {
							PaddingTop = UDim.new(0, 14),
							PaddingBottom = UDim.new(0, 14),
						}),
						TitleText = Roact.createElement("TextLabel", {
							BackgroundTransparency = 1,
							Text = self.props.titleProps.titleText,
							TextXAlignment = Enum.TextXAlignment.Center,
							TextYAlignment = Enum.TextYAlignment.Center,
							FontFace = normalizeFontFace(GetFontFromFontStyle(p.Font.Title)),
							TextSize = p.Font.Header1.RelativeSize * p.Font.BaseSize,
							TextColor3 = p.Theme.TextEmphasis.Color,
							TextTransparency = p.Theme.TextEmphasis.Transparency,
							AutomaticSize = Enum.AutomaticSize.Y,
							Size = UDim2.fromScale(1, 0),
							TextWrapped = true,
							LayoutOrder = 1,
						}),
					})
					else nil,

				Text = Roact.createElement(GenericTextLabel, {
					Text = self.props.text,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					LayoutOrder = 4,
					fontStyle = p.Font.Body,
					colorStyle = p.Theme.TextDefault,
					maxSize = self.props.maxSizeTextLabel,
				}),
				textButtonPadding = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(0, 24),
					BackgroundTransparency = 1,
					LayoutOrder = 5,
				}),
				buttonFrame = self.props.onActivated and Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 48),
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundTransparency = 1,
					LayoutOrder = 6,
				}, {
					UIPadding = Roact.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, getPageMargin(self.state.absoluteSize.X)),
						PaddingRight = UDim.new(0, getPageMargin(self.state.absoluteSize.X)),
					}),
					UISizeConstraint = Roact.createElement("UISizeConstraint", {
						MaxSize = Vector2.new(640, 48),
					}),
					Button = Roact.createElement(Button, {
						buttonType = self.props.buttonType,
						size = UDim2.fromScale(1, 1),
						position = UDim2.fromScale(0.5, 0.5),
						anchorPoint = Vector2.new(0.5, 0.5),
						onActivated = self.props.onActivated,
						icon = getCorrectedIconValue(self.props.buttonIcon), -- inferred equivalent call
						text = self.props.buttonText,
						[Roact.Ref] = self.buttonRef,
					}),
				}),
			}),
		})
	end)
end

return Roact.forwardRef(function(p, frameRef)
	return Roact.createElement(EmptyState, Cryo.Dictionary.join(p, { frameRef = frameRef }))
end)