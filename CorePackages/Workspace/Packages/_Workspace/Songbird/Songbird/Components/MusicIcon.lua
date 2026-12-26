local Songbird = script:FindFirstAncestor("Songbird")

local Foundation = require(Songbird.Parent.Foundation)
local React = require(Songbird.Parent.React)

local ReactUtils = require(Songbird.Parent.ReactUtils)
local createNextOrder = ReactUtils.createNextOrder

local getFFlagSongbirdMusicIconThumbnail = require(Songbird.Flags.getFFlagSongbirdMusicIconThumbnail)

local function MusicIcon(props)
	local nextOrder = createNextOrder()
	local tokens = Foundation.Hooks.useTokens()
	local size_900 = tokens.Size.Size_900

	local thumbnailUrl = getFFlagSongbirdMusicIconThumbnail() and props.thumbnailUrl

	return React.createElement(Foundation.View, {
		Size = UDim2.fromOffset(size_900, size_900),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ClipsDescendants = if thumbnailUrl then true else nil,
		backgroundStyle = if not thumbnailUrl
			then {
				Color3 = Color3.fromRGB(43, 45, 50),
				Transparency = 0,
			}
			else nil,

		cornerRadius = UDim.new(0, tokens.Radius.Medium),
		LayoutOrder = if getFFlagSongbirdMusicIconThumbnail() then props.layoutOrder else nil,
		ZIndex = nextOrder(),
	}, {
		Thumbnail = if thumbnailUrl
			then React.createElement(Foundation.Image, {
				tag = "size-full",
				Image = props.thumbnailUrl,
				ZIndex = nextOrder(),
			})
			else nil,

		Icon = if not thumbnailUrl
			then React.createElement(Foundation.Icon, {
				name = "icons/common/music",
				size = Foundation.Enums.IconSize.Medium,
				Position = UDim2.new(0.5, -1, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ZIndex = nextOrder(),
			})
			else nil,
	})
end

return MusicIcon