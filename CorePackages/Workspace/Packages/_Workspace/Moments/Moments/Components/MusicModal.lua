local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Songbird = require(parent.Songbird)

local IconButton = Foundation.IconButton
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View

local useLocalization = Localization.Hooks.useLocalization
local sendAudioPlayerAnalytics = Songbird.Analytics.sendAudioPlayerAnalytics
local AnalyticActions = Songbird.Analytics.AnalyticActions

local MusicThumbnailIcon = MomentsCommon.Components.MusicThumbnailIcon
local MusicThumbnailIconSize = MomentsCommon.Enums.MusicThumbnailIconSize
local FFlagMomentsAudioSaveButton = MomentsCommon.Flags.FFlagMomentsAudioSaveButton
local FFlagMomentsAudioSaveSongbirdAnalytics = require(Moments.Flags.FFlagMomentsAudioSaveSongbirdAnalytics)

local useMusicInfo = require(Moments.Hooks.useMusicInfo)

local v = { title = "Feature.Moments.Label.Music" }

local function SaveButtonWithAnalytics(props)
	local state, setState = React.useState(false)
	local onActivated = React.useCallback(function()
		sendAudioPlayerAnalytics({
			action = if state then AnalyticActions.Unlike else AnalyticActions.Like,
			songId = tostring(props.assetId),
			thumbnailId = "-1",
			source = "moments",
		})

		setState(not state)
	end, { state, props.assetId })

	return React.createElement(IconButton, {
		icon = {
			name = BuilderIcons.Icon.Bookmark,
			variant = if state then BuilderIcons.IconVariant.Filled else BuilderIcons.IconVariant.Regular,
		},
		LayoutOrder = 3,
		onActivated = onActivated,
		size = Foundation.Enums.InputSize.Medium,
		testId = "MomentsMusicSaveButton",
	})
end

local function MusicModal(props)
	local localization = useLocalization(v)
	local musicInfo = props.musicInfo

	return React.createElement(Sheet.Root, {
		isOpen = true,
		onClose = props.onClose,
		preferCenterSheet = true,
	}, {
		Header = React.createElement(Sheet.Header, nil, {
			Title = React.createElement(Text, {
				Text = localization.title,
				tag = "auto-xy text-heading-small content-emphasis",
			}),
		}),
		Content = React.createElement(Sheet.Content, nil, {
			MusicInfoContainer = React.createElement(
				View,
				{ tag = "row align-y-center gap-medium size-full-0 auto-y padding-bottom-large" },
				{
					MusicThumbnail = React.createElement(MusicThumbnailIcon, {
						assetId = musicInfo.AssetId,
						size = MusicThumbnailIconSize.Large,
					}),
					MusicInfo = React.createElement(
						View,
						{ tag = "col shrink gap-xsmall size-full-0 auto-y", LayoutOrder = 2 },
						{
							Title = React.createElement(Text, {
								tag = "auto-xy text-title-medium text-align-x-left text-align-y-top text-truncate-end content-emphasis",
								Text = musicInfo.Title or "",
								LayoutOrder = 1,
							}),
							Artist = if musicInfo.Artist
								then React.createElement(Text, {
									tag = "auto-xy text-body-small text-align-x-left text-align-y-top text-truncate-end content-neutral",
									Text = musicInfo.Artist,
									LayoutOrder = 2,
								})
								else nil,
						}
					),

					SaveButton = if FFlagMomentsAudioSaveButton and FFlagMomentsAudioSaveSongbirdAnalytics
						then React.createElement(SaveButtonWithAnalytics, {
							assetId = musicInfo.AssetId,
						})
						elseif FFlagMomentsAudioSaveButton then React.createElement(IconButton, {
							icon = BuilderIcons.Icon.Bookmark,
							LayoutOrder = 3,
							onActivated = function() end,
							size = Foundation.Enums.InputSize.Medium,
							testId = "MomentsMusicSaveButton",
						})
						else nil,
				}
			),
		}),
	})
end

return MusicModal