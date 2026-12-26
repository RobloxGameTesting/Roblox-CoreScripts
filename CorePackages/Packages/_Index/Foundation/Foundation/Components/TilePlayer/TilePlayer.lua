local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BaseTile = require(Foundation.Components.Tile.BaseTile)
local ControlState = require(Foundation.Enums.ControlState)
local Metadata = require(Foundation.Components.Metadata)
local MetadataSize = require(Foundation.Enums.MetadataSize)
local Text = require(Foundation.Components.Text)
local TileAspectRatio = require(Foundation.Enums.TileAspectRatio)
local TilePlayerAvatar = require(script.Parent.TilePlayerAvatar)
local Types = require(Foundation.Components.Types)
local UserPresence = require(Foundation.Enums.UserPresence)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withDefaults = require(Foundation.Utility.withDefaults)

local options = {
	Size = UDim2.fromScale(1, 0),
	testId = "--foundation-tile-player",
}

local function TilePlayer(player, ref)
	local result = withDefaults(player, options)
	local tokens = useTokens()
	local state, setState = React.useBinding(ControlState.Default)

	return React.createElement(BaseTile, {
		mediaAspectRatio = TileAspectRatio.Ratio1x1,
		mediaBackgroundStyle = tokens.Color.None,
		mediaContent = React.createElement(TilePlayerAvatar, {
			userId = result.userId,
			userPresence = result.userPresence,
			includeProfileFrame = result.includeProfileFrame,
			backgroundStyle = result.backgroundStyle,
			controlState = if result.onActivated then state else nil,
			testId = result.testId,
		}),
		title = React.createElement(Text, {
			Text = result.title,
			tag = "size-full-0 auto-y text-title-small text-align-x-center text-truncate-split content-emphasis",
			testId = `{result.testId}--title`,
		}),
		metadata = if result.metadata
			then React.createElement(
				View,
				{ tag = "col align-x-center size-full-0 auto-y" },
				{
					Metadata = React.createElement(Metadata, {
						text = result.metadata,
						size = MetadataSize.Small,
						testId = `{result.testId}--metadata`,
					}),
				}
			)
			else nil,

		onActivated = result.onActivated,
		onStateChanged = if result.onActivated then setState else nil,
		Size = result.Size,
		maxSize = Vector2.new(tokens.Size.Size_2400, math.huge),
		AnchorPoint = result.AnchorPoint,
		LayoutOrder = result.LayoutOrder,
		Position = result.Position,
		Visible = result.Visible,
		ZIndex = result.ZIndex,
		onAbsoluteSizeChanged = result.onAbsoluteSizeChanged,
		onAbsolutePositionChanged = result.onAbsolutePositionChanged,
		testId = result.testId,
		ref = ref,
	})
end

return React.memo(React.forwardRef(TilePlayer))