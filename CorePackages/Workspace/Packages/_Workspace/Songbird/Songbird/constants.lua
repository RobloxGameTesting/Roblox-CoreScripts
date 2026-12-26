local Songbird = script:FindFirstAncestor("Songbird")

local ReactOtter = require(Songbird.Parent.ReactOtter)

return {
	BIG_VECTOR = Vector2.new(math.huge, math.huge),

	ARTIST_NAME_HEIGHT = 14,
	TRACK_NAME_HEIGHT = 16,

	ICON_SIZE = UDim2.fromOffset(36, 36),

	WINDOW_HEIGHT = 44,

	SUBMENU_WIDTH = 200,
	ICON_BUTTON_WIDTH = 44,
}