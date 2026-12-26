local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)

local View = Foundation.View
local IconName = Foundation.Enums.IconName
local useLocalization = Localization.Hooks.useLocalization

local ScrollSection = require(AvatarExperienceProfilePictureEditor.Components.ScrollSection)
local AssetPickerCarousel = require(AvatarExperienceProfilePictureEditor.Components.AssetPicker.AssetPickerCarousel)
local AssetPickerTile = require(AvatarExperienceProfilePictureEditor.Components.AssetPicker.AssetPickerTile)
local ShopMoreCarouselTile = require(AvatarExperienceProfilePictureEditor.Components.AssetPicker.ShopMoreCarouselTile)
local getAssetPickerStatus = require(AvatarExperienceProfilePictureEditor.Utils.getAssetPickerStatus)
local TextKeys = require(AvatarExperienceProfilePictureEditor.Common.TextKeys)

local useEditProfileImageActions = require(AvatarExperienceProfilePictureEditor.Context.EditProfileImageActionsContext).useEditProfileImageActions

local function CombinedCarouselsContent(props)
	local editProfileImageActions = useEditProfileImageActions()
	local localization = useLocalization({
		emotes = TextKeys.Emotes,
		frames = TextKeys.Frames,
		shopForMore = TextKeys.ShopForMore,
	})
	local assetPickerStatus = getAssetPickerStatus(props.emotesLoading, props.emotesError)
	local showFrames = props.showFrames
	local trailingCarouselComponent
	if assetPickerStatus == "ready" then
		trailingCarouselComponent = React.createElement(ShopMoreCarouselTile, {
			label = localization.shopForMore,
			tileSize = props.tileSize,
			layoutOrder = #props.emoteItems + 1,
			onActivated = editProfileImageActions.onShopForMoreEmotes,
		})
	end

	return React.createElement(ScrollSection, {
		layoutOrder = props.layoutOrder,
		pinHeader = false,
		useInternalScroll = props.useInternalScroll,
	}, {
		Sections = React.createElement(
			View,
			{ tag = "col gap-xsmall size-full-0 auto-y" },
			{
				Emotes = React.createElement(AssetPickerCarousel, {
					title = localization.emotes,
					status = assetPickerStatus,
					onRetry = props.onRetryEmotes,
					items = props.emoteItems,
					selectedId = props.selectedEmoteId,
					onSelect = props.onSelectEmote,
					onDetailsActivated = editProfileImageActions.onOpenEmoteDetails,
					onTitleActivated = props.onExpandEmotes,
					trailingCarouselComponent = trailingCarouselComponent,
					tileSize = props.tileSize,
					layoutOrder = 1,
				}),
				Frames = if showFrames
					then React.createElement(AssetPickerCarousel, {
						title = localization.frames,
						titleLeadingIconName = IconName.RobloxPlus,
						status = getAssetPickerStatus(props.framesLoading, props.framesError),
						onRetry = props.onRetryFrames,
						bannerComponent = props.framesBannerComponent,
						items = props.frameItems,
						selectedId = props.selectedFrameId,
						onSelect = props.onSelectFrame,
						onTitleActivated = props.onExpandFrames,
						tileSize = props.tileSize,
						layoutOrder = 2,
					})
					else nil,
			}
		),
	})
end

return CombinedCarouselsContent