local parent = script.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent3.Core

local Cryo = require(parent4.Cryo)
local React = require(parent4.React)
local Foundation = require(parent4.Foundation)

local Images = require(parent2.ImageSet.Images)
local IconSize = require(parent2.ImageSet.Enum.IconSize)
local getIconSize = require(parent2.ImageSet.getIconSize)
local useSelectionCursor = require(parent2.SelectionImage.useSelectionCursor)
local CursorKind = require(parent2.SelectionImage.CursorKind)
local useStyle = require(core.Style.useStyle)
local ControlState = require(core.Control.Enum.ControlState)
local Interactable = require(core.Control.Interactable)
local useControlState = require(core.Control.useControlState)
local getContentStyle = require(core.Button.getContentStyle)

local GenericTextLabel = require(core.Text.GenericTextLabel.GenericTextLabel)
local ImageSetComponent = require(parent3.Core.ImageSet.ImageSetComponent)
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local GetTextSize = require(parent3.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent3.Core.Text.GetFontFromFontStyle)

local v = {
	hasBorder = false,
	isDisabled = false,
	isLoading = false,
	isSelected = false,
	layoutOrder = 1,
	text = "",
}

local v2 = {
	[ControlState.Default] = "SystemPrimaryContent",
	[ControlState.Hover] = "SystemPrimaryContent",
}

local v3 = {
	[ControlState.Default] = "TextDefault",
	[ControlState.Hover] = "TextEmphasis",
}

local v4 = {
	[ControlState.Default] = "SystemPrimaryContent",
	[ControlState.Hover] = "SystemPrimaryContent",
}

local v5 = {
	[ControlState.Default] = "BackgroundUIDefault",
	[ControlState.Hover] = "BackgroundUIDefault",
}

local v6 = {
	[ControlState.Default] = "SystemPrimaryDefault",
	[ControlState.Hover] = "SystemPrimaryOnHover",
}

local v7 = {
	[ControlState.Default] = "BackgroundOnHover",
	[ControlState.Hover] = "BackgroundOnHover",
}

local function Pillv2(p)
	local joined = Cryo.Dictionary.join(v, p)
	local text = joined.text

	local controlState, fn = useControlState()
	local onStateChanged = React.useCallback(function(a, b)
		if joined.onStateChanged then
			joined.onStateChanged(a, b)
		end
		fn(a, b)
	end, { joined.onStateChanged })

	local style = useStyle()
	local font = style.Font

	local selectionImageObject = useSelectionCursor(CursorKind.SmallPill)

	local v8 = if joined.isSelected then v4 else v3
	local v9 = if joined.isSelected then v6 else v5

	local contentStyle = getContentStyle(v2, controlState, style)
	local contentStyle2 = getContentStyle(v8, controlState, style)
	local contentStyle3 = getContentStyle(v9, controlState, style)
	local contentStyle4 = getContentStyle(v7, controlState, style)

	local iconSize = getIconSize(IconSize.Small)
	local baseSize = font.BaseSize
	local yOffset = font.CaptionHeader.RelativeSize * baseSize

	local x = GetTextSize(text, yOffset, GetFontFromFontStyle(font.CaptionHeader), Vector2.new(10000, 10000)).X

	local xOffset = x + 24
	local x2 = 216
	if joined.isSelected then
		local v10 = 4 + iconSize
		xOffset += v10
		x2 -= v10
	end

	if joined.isLoading then
		return React.createElement(Skeleton, {
			LayoutOrder = joined.layoutOrder,
			Size = UDim2.fromOffset(xOffset, 28),
			radius = Radius.Circle,
		})
	end

	local isHover = not joined.isSelected and controlState == ControlState.Hover

	return React.createElement(Interactable, {
		Size = UDim2.new(0, xOffset, 0, 28),
		BackgroundColor3 = contentStyle3.Color,
		BackgroundTransparency = contentStyle3.Transparency,
		ImageColor3 = contentStyle3.Color,
		ImageTransparency = contentStyle3.Transparency,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		LayoutOrder = joined.layoutOrder,
		ScaleType = Enum.ScaleType.Slice,
		isDisabled = joined.isDisabled,

		SelectionImageObject = selectionImageObject,
		[React.Event.Activated] = if not joined.isLoading then joined.onActivated else nil,
		onStateChanged = onStateChanged,
		ref = joined.controlRef,
		NextSelectionLeft = joined.NextSelectionLeft,
		NextSelectionRight = joined.NextSelectionRight,
		NextSelectionUp = joined.NextSelectionUp,
		NextSelectionDown = joined.NextSelectionDown,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		UISizeConstraint = React.createElement("UISizeConstraint", {
			MinSize = Vector2.new(28, 28),
			MaxSize = Vector2.new(240, 28),
		}),
		BackgroundLayer2 = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			BackgroundColor3 = contentStyle4.Color,
			BackgroundTransparency = if isHover then contentStyle4.Transparency else 1,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			UIStroke = if joined.hasBorder
				then React.createElement("UIStroke", {
					Color = style.Theme.Divider.Color,
					Transparency = style.Theme.Divider.Transparency,
					Thickness = 1,
				})
				else nil,

			Content = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(0, x + 4 + iconSize, 1, 0),
				ClipsDescendants = true,
				BackgroundTransparency = 1,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					Padding = UDim.new(0, 4),
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				TextArea = string.len(text) > 0 and React.createElement("Frame", {
					Size = UDim2.fromOffset(x, yOffset),
					LayoutOrder = 1,
					BackgroundTransparency = 1,
				}, {
					PillText = React.createElement(GenericTextLabel, {
						Text = text,
						BackgroundTransparency = 1,
						fontStyle = font.CaptionHeader,
						colorStyle = contentStyle2,
						TextTruncate = Enum.TextTruncate.AtEnd,
						Size = UDim2.fromOffset(x2, yOffset),
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
					}),
					React.createElement("UISizeConstraint", { MaxSize = Vector2.new(x2, 28) }),
				}),
				CloseIcon = joined.isSelected and React.createElement(ImageSetComponent.Label, {
					LayoutOrder = 2,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(iconSize, iconSize),
					BackgroundTransparency = 1,
					Image = Images["icons/navigation/close_small"],
					ImageColor3 = contentStyle.Color,
					ImageTransparency = contentStyle.Transparency,
				}),
				UISizeConstraint = React.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(216, 28),
				}),
			}),
		}),
	})
end

return React.forwardRef(function(p, controlRef)
	return React.createElement(Pillv2, Cryo.Dictionary.join(p, { controlRef = controlRef }))
end)