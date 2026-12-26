local Songbird = script:FindFirstAncestor("Songbird")

local React = require(Songbird.Parent.React)

local ChromeWindow = require(Songbird.Components.ChromeWindow)
local useCurrentSong = require(Songbird.Hooks.useCurrentSong)

local getFFlagSongbirdMusicIconThumbnail = require(Songbird.Flags.getFFlagSongbirdMusicIconThumbnail)
local useSongAlbumArt = require(Songbird.Hooks.useSongAlbumArt)

local useCallback = React.useCallback
local useMemo = React.useMemo

local function ChromeWindowWrapper(props)
	local currentSong = useCurrentSong()

	local assetId = useMemo(function()
		return if currentSong then tonumber(currentSong.metadata.AssetId) else nil
	end, { currentSong })

	local meetsCriteria = getFFlagSongbirdMusicIconThumbnail() and currentSong and currentSong.meetsCriteria
	local songAlbumArt = useSongAlbumArt(if meetsCriteria then assetId else nil)
	local thumbnailUrl = if meetsCriteria then songAlbumArt.value else nil

	local onToggleLike = useCallback(function()
		if currentSong then
			currentSong.toggleFavorite()
		end
	end, { currentSong })

	return React.createElement(ChromeWindow, {
		song = if currentSong
			then {
				title = currentSong.metadata.Title,
				artists = { currentSong.metadata.Artist },
				isLiked = currentSong.isFavorited,
				meetsCriteria = currentSong.meetsCriteria,
				thumbnailUrl = thumbnailUrl,
			}
			else nil,

		isFocused = props.isFocused,
		maxSize = props.maxSize,
		onToggleLike = onToggleLike,
		onClose = props.onClose,
		onUnfocus = props.onUnfocus,
	})
end

return ChromeWindowWrapper