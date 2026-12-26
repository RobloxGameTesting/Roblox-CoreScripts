local Songbird = script:FindFirstAncestor("Songbird")

local constants = require(Songbird.constants)
local Cryo = require(Songbird.Parent.Cryo)
local Foundation = require(Songbird.Parent.Foundation)
local React = require(Songbird.Parent.React)
local ReactUtils = require(Songbird.Parent.ReactUtils)
local Localization = require(Songbird.Parent.Localization)

local ChromeWindowFrame = require(Songbird.Components.ChromeWindowFrame)
local MarqueeScroller = require(Songbird.Components.MarqueeScroller)
local MusicIcon = require(Songbird.Components.MusicIcon)
local LikeButton = require(Songbird.Components.LikeButton)
local TrackingAudioIcon = require(Songbird.Components.TrackingAudioIcon)

local useLocalization = Localization.Hooks.useLocalization
local createNextOrder = ReactUtils.createNextOrder
local useCallback = React.useCallback
local useMemo = React.useMemo

local _ = {
	Loading = "Loading",
	Unverified = "Unverified",
	MeetsCriteria = "MeetsCriteria",
}

local v = {
	isLoading = false,
	maxSize = Vector2.new(300, math.huge),
}

local function ChromeWindow(p)
	local joined = Cryo.Dictionary.join(v, p)
	local nextOrder = createNextOrder()

	local result = useMemo(function(): string
		if joined.isLoading then
			return "Loading"
		end

		if joined.song then
			if joined.song.meetsCriteria then
				return "MeetsCriteria"
			end
			return "Unverified"
		end

		return "Loading"
	end, { joined.isLoading, joined.song })

	local flag = result ~= "MeetsCriteria"

	local localization = useLocalization({
		windowTitle = "CoreScripts.TopBar.Music",
		musicLoading = "CoreScripts.TopBar.MusicLoading",
		musicUnverified = "CoreScripts.TopBar.MusicNotVerified",
	})

	local onFavorite = useCallback(function()
		if joined.onToggleLike then
			joined.onToggleLike()
		end
	end, { joined.onToggleLike })

	local text = useMemo(function(): string?
		if joined.song then
			return table.concat(joined.song.artists, ", ")
		end
		return nil
	end, { joined.song })
	local actions

	if flag then
		actions = {}
	else
		actions = {
			LikeButtonWrapper = React.createElement(
				Foundation.View,
				{ tag = "auto-xy padding-right-xsmall" },
				{
					LikeButton = React.createElement(LikeButton, {
						isFavorited = if joined.song then joined.song.isLiked else false,
						onFavorite = onFavorite,
					}),
				}
			),
		}
	end

	return React.createElement(ChromeWindowFrame, {
		title = localization.windowTitle,
		maxSize = joined.maxSize,
		actions = actions,
		isFocused = joined.isFocused,
		onClose = joined.onClose,
		onUnfocus = joined.onUnfocus,
	}, {
		Body = React.createElement(Foundation.View, {
			Size = UDim2.new(1, 0, 0, constants.WINDOW_HEIGHT),
			tag = "col auto-x align-y-center",
		}, {
			InvalidAudio = if result ~= "MeetsCriteria"
				then React.createElement(
					Foundation.View,
					{ tag = "auto-x size-0-full gap-medium row align-y-center" },
					{
						Icon = React.createElement(TrackingAudioIcon, {
							isMoving = result == "Unverified",
						}),

						Alert = React.createElement(Foundation.Text, {
							tag = "auto-xy text-body-medium content-emphasis shrink text-wrap text-align-x-left text-align-y-center",
							Text = if result == "Unverified"
								then localization.musicUnverified
								else localization.musicLoading,
							LayoutOrder = nextOrder(),
						}),
					}
				)
				else nil,

			NowPlaying = result == "MeetsCriteria" and React.createElement(
				Foundation.View,
				{ tag = "auto-xy row gap-medium flex-between align-y-center" },
				{
					Icon = React.createElement(MusicIcon, {
						layoutOrder = nextOrder(),
						thumbnailUrl = if joined.song then joined.song.thumbnailUrl else nil,
					}),

					SongInfo = React.createElement(Foundation.View, {
						tag = "auto-xy col gap-xsmall shrink clip",
						LayoutOrder = nextOrder(),
					}, {
						Title = React.createElement(MarqueeScroller, {
							speed = if flag then 0 else nil,
							LayoutOrder = nextOrder(),
						}, {
							Label = React.createElement(Foundation.Text, {
								tag = "auto-xy shrink text-title-medium content-emphasis",
								Text = if joined.song then joined.song.title else "",
							}),
						}),

						Artists = React.createElement(Foundation.Text, {
							tag = "auto-xy shrink text-body-small content-default",
							Text = text,
							TextTruncate = Enum.TextTruncate.AtEnd,
							LayoutOrder = nextOrder(),
						}),
					}),
				}
			),
		}),
	})
end

return ChromeWindow