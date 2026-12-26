local MusicPicker = script:FindFirstAncestor("MusicPicker")
local parent = MusicPicker.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)

local Image = Foundation.Image
local IconButton = Foundation.IconButton
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View
local getRbxThumb = Foundation.Utility.getRbxThumb

local useAssetFetchStatus = RoactUtils.Hooks.useAssetFetchStatus

local MusicPickerContext = require(MusicPicker.Context.MusicPickerContext)
local MusicPickerTypes = require(MusicPicker.Types.MusicPickerTypes)

local PlayLarge = BuilderIcons.Icon.PlayLarge
local PauseLarge = BuilderIcons.Icon.PauseLarge
local Bookmark = BuilderIcons.Icon.Bookmark

local function MusicPickerRow(props)
	local item = props.item
	local musicPicker = React.useContext(MusicPickerContext)

	local flag = musicPicker.previewingId == item.id
	local flag2 = musicPicker.savedIds[item.id] == true

	local rbxThumb = getRbxThumb(Foundation.Enums.ThumbnailType.Asset, item.thumbnailAssetId)
	local isSuccess = useAssetFetchStatus(rbxThumb) == Enum.AssetFetchStatus.Success

	local onActivated = React.useCallback(function()
		props.onSelect(item.id)
	end, { props.onSelect, item.id })

	local onActivated2 = React.useCallback(function()
		musicPicker.togglePreview(item.id)
	end, { musicPicker.togglePreview, item.id })

	local onActivated3 = React.useCallback(function()
		musicPicker.toggleSaved(item.id)
	end, { musicPicker.toggleSaved, item.id })

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		onActivated = onActivated,
		tag = "row align-x-left align-y-center gap-medium size-full-0 auto-y padding-x-xsmall padding-y-small radius-medium",
	}, {
		Thumbnail = React.createElement(Image, {
			BackgroundTransparency = 1,
			cornerRadius = UDim.new(0, 8),
			Image = rbxThumb,
			LayoutOrder = 1,
			ScaleType = Enum.ScaleType.Fit,
			tag = "position-center-center anchor-center-center size-1200",
		}, {
			Skeleton = if not isSuccess
				then React.createElement(Skeleton, {
					radius = Radius.Medium,
					Size = UDim2.fromScale(1, 1),
				})
				else nil,
		}),

		MusicInfo = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col shrink gap-xxsmall size-full-0 auto-y" },
			{
				Title = React.createElement(Text, {
					Text = item.title or "",
					tag = "auto-xy text-title-medium text-align-x-left text-align-y-top text-truncate-end content-emphasis",
				}),

				Artist = React.createElement(Text, {
					Text = item.artist or "",
					tag = "auto-xy text-body-small text-align-x-left text-align-y-top text-truncate-end content-neutral",
				}),
			}
		),

		Controls = React.createElement(
			View,
			{ LayoutOrder = 3, tag = "row align-x-right align-y-center gap-small auto-xy" },
			{
				PreviewButton = React.createElement(IconButton, {
					icon = if flag then PauseLarge else PlayLarge,
					isCircular = true,
					LayoutOrder = 1,
					onActivated = onActivated2,
					size = Foundation.Enums.IconSize.Small,
					variant = Foundation.Enums.ButtonVariant.Standard,
				}),

				SaveButton = if musicPicker.showSaveButton
					then React.createElement(IconButton, {
						icon = {
							name = Bookmark,
							variant =
								if flag2 then BuilderIcons.IconVariant.Filled else BuilderIcons.IconVariant.Regular,
						},
						isCircular = true,
						LayoutOrder = 2,
						onActivated = onActivated3,
						size = Foundation.Enums.IconSize.Small,
						variant = Foundation.Enums.ButtonVariant.Utility,
					})
					else nil,
			}
		),
	})
end

return MusicPickerRow