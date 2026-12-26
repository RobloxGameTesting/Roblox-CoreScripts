local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local CardMediaPlacement = require(Foundation.Enums.CardMediaPlacement)
local ControlState = require(Foundation.Enums.ControlState)
local MediaScrimType = require(Foundation.Enums.MediaScrimType)

local MediaScrim = require(script.Parent.MediaScrim)
local Image = require(Foundation.Components.Image)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local cardMediaLayout = require(script.Parent.Parent.cardMediaLayout)
local getStateLayerStyle = require(Foundation.Components.Interactable.getStateLayerStyle)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function CardMedia(props)
	local tokens = useTokens()
	local scale, setScale = React.useBinding(1)
	local size = React.useMemo(function()
		return React.joinBindings({ size = props.bodyAbsoluteSize, scale = scale }):map(function(value)
			return UDim2.fromOffset(value.size.X / value.scale, value.size.Y / value.scale)
		end)
	end, { props.bodyAbsoluteSize, scale })
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		if guiObject.AbsoluteSize.X > 0 then
			setScale(guiObject.AbsoluteSize.X / 100)
		end
	end, {})
	local backgroundStyle = React.useMemo(function()
		if props.controlState then
			return (props.controlState:map(function(value)
				return getStateLayerStyle(tokens, nil, value)
			end))
		end
		return nil
	end, { props.controlState, tokens })
	local udim
	local sizeConstraint
	local flexItem
	if cardMediaLayout.isSidePlacement(props.placement) then
		udim = UDim2.new(0, props.width, if props.isFillHeight then 1 else 0, 0)
		sizeConstraint = {
			MaxSize = Vector2.new(props.width, math.huge),
		}
		flexItem = {
			FlexMode = Enum.UIFlexMode.Shrink,
			ItemLineAlignment = Enum.ItemLineAlignment.Stretch,
		}
	elseif props.placement ~= CardMediaPlacement.Background then
		udim = UDim2.new(1, 0, 0, props.bottomHeight)
	end

	local image = React.createElement(
		Image,
		{
			Image = props.image,
			ScaleType = Enum.ScaleType.Crop,
			tag = props.tag,
			Size = udim,
			sizeConstraint = sizeConstraint,
			flexItem = flexItem,
			LayoutOrder = if props.placement == CardMediaPlacement.Start then 0 else 2,
			testId = `{props.testId}--image`,
		},
		if props.placement == CardMediaPlacement.Background then {
			MediaScrim = React.createElement(MediaScrim, {
				scrimType = props.scrimType,
				tag = props.tag,
				testId = `{props.testId}--media-scrim`,
			}),
		} else nil
	)

	if props.placement ~= CardMediaPlacement.Background then
		return image
	end

	return React.createElement(View, {
		Size = size,
		ZIndex = 0,
	}, {
		Reference = React.createElement(View, {
			Size = UDim2.fromOffset(100, 0),
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			testId = `{props.testId}--scale-reference`,
		}),
		Image = image,
		StateLayer = if backgroundStyle
			then React.createElement(View, {
				tag = props.tag,
				backgroundStyle = backgroundStyle,
				ZIndex = 2,
				testId = `{props.testId}--state-layer`,
			})
			else nil,
	})
end

return CardMedia