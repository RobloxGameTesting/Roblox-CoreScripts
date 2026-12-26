local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BuilderIcons = require(parent.BuilderIcons)
local ControlState = require(Foundation.Enums.ControlState)
local Flags = require(Foundation.Utility.Flags)
local Icon = require(Foundation.Components.Icon)
local TileIconIndicator = require(script.Parent.TileIconIndicator)
local View = require(Foundation.Components.View)
local blendColors = require(Foundation.Utility.blendColors)
local getStateLayerStyle = require(Foundation.Components.Interactable.getStateLayerStyle)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function TileIconMedia(props)
	local tokens = useTokens()
	local size_600 = tokens.Size.Size_600
	local size_1000 = tokens.Size.Size_1000
	local size_ = if Flags.FoundationTileIconMatchHandoff then tokens.Size.Size_1600 else tokens.Size.Size_1200

	local size_800 = tokens.Size.Size_800

	local state, setState = React.useBinding(0)
	local isCompact, setIsCompact = React.useState(false)
	local state2, setState2
	if Flags.FoundationTileIconMatchHandoff then
		state2, setState2 = React.useState(false)
	end
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
		setIsCompact(guiObject.AbsoluteSize.X <= size_)
		if Flags.FoundationTileIconMatchHandoff then
			setState2(guiObject.AbsoluteSize.X <= size_800)
		end
	end, { size_, size_800 })

	return React.createElement(View, {
		tag = "size-full-full radius-circle",

		backgroundStyle = if props.controlState
			then props.controlState:map(function(value)
				return blendColors(tokens.Color.Shift.Shift_200, getStateLayerStyle(tokens, nil, value))
			end)
			else tokens.Color.Shift.Shift_200,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		testId = `{props.testId}--circle`,
	}, {
		Icon = React.createElement(Icon, {
			name = props.icon,
			variant = props.iconVariant,
			size = state:map(function(value: number): number
				local value2 = math.round(value * 0.4)
				return if Flags.FoundationTileIconMatchHandoff then value2 else math.clamp(value2, size_600, size_1000)
			end),
			style = tokens.Color.Content.Emphasis,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			testId = `{props.testId}--icon`,
		}),
		Indicator = if props.indicator
			then React.createElement(TileIconIndicator, {
				indicator = props.indicator,
				isCompact = isCompact,
				isDotOnly = state2 == true,
				testId = props.testId,
			})
			else nil,
	})
end

return React.memo(TileIconMedia)