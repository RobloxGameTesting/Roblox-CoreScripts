local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local IconButton = Foundation.IconButton
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View

local PlayLarge = BuilderIcons.Icon.PlayLarge
local PauseLarge = BuilderIcons.Icon.PauseLarge

local MusicThumbnailIcon = MomentsCommon.Components.MusicThumbnailIcon
local RadialProgressBar = require(MomentsCreation.Components.RadialProgressBar)

local useBinding = React.useBinding
local useEffect = React.useEffect
local useMusicInfo = require(MomentsCreation.Hooks.useMusicInfo)

local MusicThumbnailIconSize = MomentsCommon.Enums.MusicThumbnailIconSize

local function MusicPreviewItem(props)
	local musicInfo = useMusicInfo(props.musicAssetId)
	local progress, setProgress = useBinding(props.progress or 0)

	useEffect(function()
		setProgress(props.progress or 0)
	end, { props.progress })

	local callback = React.useCallback(function()
		if props.onMusicSelected then
			props.onMusicSelected(props.musicAssetId)
		end
	end, { props.onMusicSelected, props.musicAssetId })

	local onActivated = React.useCallback(function()
		if props.togglePreviewMusic then
			props.togglePreviewMusic(props.musicAssetId)
		end
	end, { props.togglePreviewMusic, props.musicAssetId })

	if musicInfo == nil then
		return React.createElement(Skeleton, { Size = UDim2.new(1, 0, 0, 64) })
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		onActivated = if props.onMusicSelected then callback else nil,
		tag = "row align-x-left align-y-center gap-medium auto-y padding-x-xsmall padding-y-small radius-medium",
		Size = UDim2.fromScale(1, 0),
	}, {
		MusicThumbnail = React.createElement(MusicThumbnailIcon, {
			assetId = musicInfo.AssetId,
			size = MusicThumbnailIconSize.Large,
		}),

		MusicInfo = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col shrink gap-xsmall size-full-0 auto-y" },
			{
				Title = React.createElement(Text, {
					Text = musicInfo.Title or "",
					tag = "auto-xy text-body-medium text-align-x-left text-align-y-top text-truncate-end content-emphasis",
				}),

				Artist = React.createElement(Text, {
					Text = musicInfo.Artist or "",
					tag = "auto-xy text-body-small text-align-x-left text-align-y-top text-truncate-end content-neutral",
				}),
			}
		),

		PlaybackButton = if props.togglePreviewMusic
			then React.createElement(
				View,
				{
					LayoutOrder = 3,
					tag = "position-center-center anchor-center-center size-900-900 padding-xxsmall radius-circle clip",
				},
				{
					PlaybackIndicator = React.createElement(IconButton, {
						icon = if props.isPreviewing then PauseLarge else PlayLarge,
						isCircular = true,
						onActivated = onActivated,
						size = Foundation.Enums.IconSize.Small,
						variant = Foundation.Enums.ButtonVariant.Standard,
					}),

					ProgressBar = if props.progress ~= nil
						then React.createElement(RadialProgressBar, { progress = progress })
						else nil,
				}
			)
			else nil,
	})
end

return MusicPreviewItem