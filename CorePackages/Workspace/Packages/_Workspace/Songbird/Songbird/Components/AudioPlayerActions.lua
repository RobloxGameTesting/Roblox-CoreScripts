local Songbird = script:FindFirstAncestor("Songbird")

local CoreGui = game:GetService("CoreGui")

local React = require(Songbird.Parent.React)
local ReactUtils = require(Songbird.Parent.ReactUtils)
local ReactRoblox = require(Songbird.Parent.ReactRoblox)
local Foundation = require(Songbird.Parent.Foundation)
local Localization = require(Songbird.Parent.Localization)

local CustomFoundationChip = require(Songbird.Components.CustomFoundationChip)
local AnalyticActions = require(Songbird.Analytics.AnalyticActions)
local sendAudioPlayerAnalytics = require(Songbird.Analytics.sendAudioPlayerAnalytics)
local types = require(Songbird.types)
local ReportSongDialog = require(Songbird.Components.ReportSongDialog)

local GetFFlagSongDetailsPageDesignPass = require(Songbird.Parent.SharedFlags).GetFFlagSongDetailsPageDesignPass

local useLocalization = Localization.Hooks.useLocalization
local useCallback = React.useCallback
local useState = React.useState
local createNextOrder = ReactUtils.createNextOrder

local function AudioPlayerActions(props)
	local localization = useLocalization({
		favorite = "Feature.SongDetails.Action.Favorite",
		report = "Feature.SongDetails.Action.Report",
	})

	local state, setState = useState(false)
	local nextOrder = createNextOrder()

	local callback = useCallback(
		function(action)
			local songId = props.audio.assetId:gsub("rbxassetid://", "")
			local thumbnailId
			if props.audio.thumbnailAssetId then
				thumbnailId = props.audio.thumbnailAssetId:gsub("rbxassetid://", "")
			end

			sendAudioPlayerAnalytics({
				action = action,
				songId = songId,
				thumbnailId = thumbnailId or "-1",
				source = props.analyticsSource,
			})
		end,
		{
			props.audio.assetId,
			props.audio.thumbnail,
			props.audio.thumbnailAssetId,
			props.analyticsSource,
		}
	)

	local onActivated = useCallback(
		function()
			if props.audio.isLiked then
				if props.onUnlike then
					callback(AnalyticActions.Unlike)
					props.onUnlike()
				end
			elseif props.onLike then
				callback(AnalyticActions.Like)
				props.onLike()
			end
		end,
		{
			props.audio.isLiked,
			props.onLike,
			props.onUnlike,
			callback,
		}
	)

	local onActivated2 = useCallback(function()
		callback(AnalyticActions.StartAudioReport)
		setState(true)
	end, {})

	local callback2 = useCallback(function()
		setState(false)
	end, {})

	return React.createElement(Foundation.View, {
		tag = "auto-xy row gap-small",
		LayoutOrder = props.LayoutOrder,
	}, {
		Favorite = if GetFFlagSongDetailsPageDesignPass()
			then React.createElement(Foundation.Chip, {
				text = localization.favorite,
				leading = {
					iconName = Foundation.Enums.IconName.Star,
					iconVariant = if props.audio.isLiked then Foundation.Enums.IconVariant.Filled else nil,
				},
				onActivated = onActivated,
				LayoutOrder = nextOrder(),
			})
			else React.createElement(CustomFoundationChip, {
				LayoutOrder = nextOrder(),
				text = localization.favorite,
				icon = props.audio.isLiked and "icons/actions/favoriteOn" or "icons/actions/favoriteOff",
				onActivated = onActivated,
			}),

		Report = if GetFFlagSongDetailsPageDesignPass()
			then React.createElement(Foundation.Chip, {
				text = localization.report,
				leading = { iconName = Foundation.Enums.IconName.Flag },
				onActivated = onActivated2,
				LayoutOrder = nextOrder(),
			})
			else React.createElement(CustomFoundationChip, {
				LayoutOrder = nextOrder(),
				text = localization.report,
				icon = "icons/actions/feedback",
				onActivated = onActivated2,
			}),

		ReportDialog = state and ReactRoblox.createPortal(
			React.createElement("ScreenGui", {
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				DisplayOrder = 2,
			}, {
				Background = React.createElement(Foundation.View, {
					tag = "size-full row align-y-center align-x-center bg-over-media-100",
					stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
					onActivated = callback2,
				}, {
					Dialog = React.createElement(ReportSongDialog, {
						audio = props.audio,
						analyticsSource = props.analyticsSource or "unknown",
						onClose = callback2,
					}),
				}),
			}),
			CoreGui
		),
	})
end

return AudioPlayerActions