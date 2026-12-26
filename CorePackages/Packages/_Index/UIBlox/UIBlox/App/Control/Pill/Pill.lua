local parent = script.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent3.Core

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local Foundation = require(parent4.Foundation)

local IconSize = require(parent2.ImageSet.Enum.IconSize)
local getIconSize = require(parent2.ImageSet.getIconSize)
local withStyle = require(core.Style.withStyle)
local validateImageSetData = require(core.ImageSet.Validator.validateImageSetData)
local ControlState = require(core.Control.Enum.ControlState)
local Interactable = require(core.Control.Interactable)
local getContentStyle = require(core.Button.getContentStyle)

local GenericTextLabel = require(core.Text.GenericTextLabel.GenericTextLabel)
local ImageSetComponent = require(parent3.Core.ImageSet.ImageSetComponent)
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local GetTextSize = require(parent3.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent3.Core.Text.GetFontFromFontStyle)

local Pill = Roact.PureComponent:extend("Pill")

Pill.validateProps = t.strictInterface({
	text = t.optional(t.string),

	isSelected = t.optional(t.boolean),

	isDisabled = t.optional(t.boolean),

	isLoading = t.optional(t.boolean),

	icon = t.union(t.string, validateImageSetData),

	onActivated = t.callback,
})

Pill.defaultProps = {
	text = "",
	isSelected = false,
	isDisabled = false,
	isLoading = false,
}

function Pill:init()
	self.state = { controlState = ControlState.Initialize }
end

function Pill:render()
	return withStyle(function(p)
		local font = p.Font

		local isSelected = self.props.isSelected
		local isDisabled = self.props.isDisabled
		local isLoading = self.props.isLoading
		local icon = self.props.icon
		local text = self.props.text
		local onActivated = self.props.onActivated

		local v = {
			[ControlState.Default] = isSelected and "SystemPrimaryContent" or "IconDefault",
			[ControlState.Hover] = isSelected and "SystemPrimaryContent" or "IconEmphasis",
		}
		local v2 = {
			[ControlState.Default] = isSelected and "SystemPrimaryContent" or "TextDefault",
			[ControlState.Hover] = isSelected and "SystemPrimaryContent" or "TextEmphasis",
		}
		local v3 = {
			[ControlState.Default] = isSelected and "SystemPrimaryDefault" or "BackgroundUIDefault",
			[ControlState.Hover] = isSelected and "SystemPrimaryOnHover" or "BackgroundUIDefault",
		}

		local contentStyle = getContentStyle(v, self.state.controlState, p)
		local contentStyle2 = getContentStyle(v2, self.state.controlState, p)
		local contentStyle3 = getContentStyle(v3, self.state.controlState, p)

		local iconSize = getIconSize(IconSize.Small)
		local baseSize = font.BaseSize
		local yOffset = font.CaptionHeader.RelativeSize * baseSize

		local x = GetTextSize(text, yOffset, GetFontFromFontStyle(font.CaptionHeader), Vector2.new(10000, 10000)).X

		local v4 = x + 24
		local x2 = 240 - (28 + iconSize)

		return not isLoading and Roact.createElement(Interactable, {
			Size = UDim2.new(0, v4 + 4 + iconSize, 0, 28),
			BackgroundColor3 = contentStyle3.Color,
			BackgroundTransparency = contentStyle3.Transparency,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			isDisabled = isDisabled,
			[Roact.Event.Activated] = not isLoading and onActivated or nil,
			onStateChanged = function(_, controlState)
				self:setState({ controlState = controlState })
			end,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				Padding = UDim.new(0, 0),
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			Content = Roact.createElement("Frame", {
				Size = UDim2.new(0, x + 4 + iconSize, 1, 0),
				ClipsDescendants = true,
				BackgroundTransparency = 1,
			}, {
				UIListLayout = Roact.createElement("UIListLayout", {
					Padding = UDim.new(0, 4),
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				Icon = Roact.createElement(ImageSetComponent.Label, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(iconSize, iconSize),
					BackgroundTransparency = 1,
					Image = icon,
					ImageColor3 = contentStyle.Color,
					ImageTransparency = contentStyle.Transparency,
				}),
				TextArea = string.len(text) > 0 and Roact.createElement("Frame", {
					Size = UDim2.fromOffset(x, yOffset),
					LayoutOrder = 2,
					BackgroundTransparency = 1,
				}, {
					PillText = Roact.createElement(GenericTextLabel, {
						Text = text,
						BackgroundTransparency = 1,
						fontStyle = font.CaptionHeader,
						colorStyle = contentStyle2,
						TextTruncate = Enum.TextTruncate.AtEnd,
						Size = UDim2.fromOffset(x2, yOffset),
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						[Roact.Ref] = self.PillText,
					}),
					Roact.createElement("UISizeConstraint", { MaxSize = Vector2.new(x2, 28) }),
				}),
				UISizeConstraint = Roact.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(216, 28),
				}),
			}),
			UICorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			UISizeConstraint = Roact.createElement("UISizeConstraint", {
				MaxSize = Vector2.new(240, 28),
			}),
		}) or Roact.createElement(Skeleton, {
			Size = UDim2.fromOffset(v4 + 4 + iconSize, 28),
			radius = Radius.Circle,
		})
	end)
end

return Pill