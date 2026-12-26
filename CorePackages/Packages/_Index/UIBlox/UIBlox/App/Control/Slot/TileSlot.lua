local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local core = parent4.Core

local React = require(parent5.React)
local Foundation = require(parent5.Foundation)

local ControlState = require(core.Control.Enum.ControlState)
local getContentStyle = require(core.Button.getContentStyle)

local Interactable = require(core.Control.Interactable)

local useStyle = require(core.Style.useStyle)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local Skeleton = Foundation.Skeleton
local GenericTextLabel = require(core.Text.GenericTextLabel.GenericTextLabel)
local Images = require(parent3.ImageSet.Images)
local IconSize = require(parent3.ImageSet.Enum.IconSize)
local getIconSize = require(parent3.ImageSet.getIconSize)

local component_assetscircle_9 = Images["component_assets/circle_9"]
local component_assetscircle_9_stroke_1 = Images["component_assets/circle_9_stroke_1"]

local v = {
	[ControlState.Default] = "SecondaryDefault",
	[ControlState.Hover] = "SecondaryOnHover",
}

local v2 = {
	[ControlState.Default] = "SecondaryDefault",
	[ControlState.Hover] = "SecondaryDefault",
}

local v3 = {
	[ControlState.Default] = "TextDefault",
	[ControlState.Hover] = "TextEmphasis",
}

local v4 = {
	[ControlState.Default] = "TextEmphasis",
	[ControlState.Hover] = "TextEmphasis",
}

local v5 = { [ControlState.Default] = "BackgroundMuted" }

local v6 = { [ControlState.Default] = "PlaceHolder" }

local v7 = { [ControlState.Default] = "PlaceHolder" }

local v8 = { [ControlState.Default] = "TextEmphasis" }

local function TileSlot(props)
	local state, setState = React.useState(ControlState.Initialize)
	local state2, setState2 = React.useState(false)

	local callback = React.useCallback(function()
		props.onActivated(props.index)
	end, { props.onActivated, props.index })

	local onStateChanged = React.useCallback(function(p, p2)
		setState(p2)

		if p2 == ControlState.Hover then
			setState2(true)
		else
			setState2(false)
		end

		if props.onStateChanged then
			props.onStateChanged(p, p2)
		end
	end, { props.onStateChanged })

	local style = useStyle()

	local isDisabled = props.isDisabled
	local isLoading = props.isLoading
	local v9 = isDisabled and ControlState.Disabled or state
	local isSelected = props.isSelected
	local v10 = state2 or isSelected

	local contentStyle = isSelected and getContentStyle(v2, v9, style) or getContentStyle(v, v9, style)
	local contentStyle2 = isSelected and getContentStyle(v4, v9, style) or getContentStyle(v3, v9, style)
	local contentStyle3 = getContentStyle(v8, v9, style)

	local contentStyle4 = isSelected and getContentStyle(v6, v9, style) or getContentStyle(v5, v9, style)
	local contentStyle5 = getContentStyle(v7, v9, style)
	local subHeader1 = style.Font.SubHeader1
	local thumbnail = props.thumbnail

	local hasThumbnail = props.thumbnail ~= nil
	local hasDisplayText = props.displayText ~= nil
	local v11 = isDisabled or isLoading
	if v11 then
		v10 = false
	end

	return React.createElement(Interactable, {
		Size = UDim2.fromOffset(48, 48),
		Position = props.position or UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		onStateChanged = onStateChanged,
		[React.Event.Activated] = not v11 and callback or nil,
	}, {
		Button = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, {
			Background = React.createElement(ImageSetComponent.Label, {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0, 0),
				BackgroundTransparency = 1,
				Image = component_assetscircle_9,
				ImageColor3 = hasDisplayText and contentStyle4.Color or contentStyle5.Color,
				ImageTransparency = hasDisplayText and contentStyle4.Transparency or contentStyle5.Transparency,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(4, 4, 5, 5),
				ZIndex = 1,
			}),

			Border = if v10
				then React.createElement(ImageSetComponent.Label, {
					Size = UDim2.fromScale(1, 1),
					Position = UDim2.fromScale(0, 0),
					BackgroundTransparency = 1,
					Image = component_assetscircle_9_stroke_1,
					ImageColor3 = contentStyle.Color,
					ImageTransparency = contentStyle.Transparency,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(4, 4, 5, 5),
					ZIndex = 2,
				})
				else nil,

			ButtonContentLayer = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0, 0),
				BackgroundTransparency = 1,
				ZIndex = 3,
			}, {
				Thumbnail = if not isLoading and hasThumbnail
					then React.createElement(ImageSetComponent.Label, {
						Size = UDim2.fromOffset(getIconSize(IconSize.Medium), getIconSize(IconSize.Medium)),
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Image = thumbnail,
						ImageColor3 = contentStyle3.Color,
						ImageTransparency = contentStyle3.Transparency,
						ZIndex = 3,
					})
					else nil,

				Text = if not isLoading and hasDisplayText
					then React.createElement(GenericTextLabel, {
						Size = UDim2.new(1, -24, 1, -24),
						BackgroundTransparency = 1,
						Text = props.displayText,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						fontStyle = subHeader1,
						colorStyle = contentStyle2,
						ZIndex = 3,
					})
					else nil,

				LoadingShimmer =
					if isLoading then React.createElement(Skeleton, { Size = UDim2.fromScale(1, 1) }) else nil,
			}),
		}),
	})
end

return TileSlot