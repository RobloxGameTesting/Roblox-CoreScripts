local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)

local View = Foundation.View
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize
local useLocalization = Localization.Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens

local ScrollSection = require(AvatarExperienceProfilePictureEditor.Components.ScrollSection)
local SectionHeader = require(AvatarExperienceProfilePictureEditor.Components.SectionTitle.SectionHeader)
local AssetPickerGrid = require(AvatarExperienceProfilePictureEditor.Components.AssetPicker.AssetPickerGrid)
local VirtualizedFeedContainer = require(AvatarExperienceProfilePictureEditor.Components.AssetPicker.VirtualizedFeedContainer)
local getAssetPickerStatus = require(AvatarExperienceProfilePictureEditor.Utils.getAssetPickerStatus)
local TextKeys = require(AvatarExperienceProfilePictureEditor.Common.TextKeys)

local useEditProfileImageActions = require(AvatarExperienceProfilePictureEditor.Context.EditProfileImageActionsContext).useEditProfileImageActions

local function ExpandedEmotesGridContent(props)
	local tokens = useTokens()
	local editProfileImageActions = useEditProfileImageActions()
	local localization = useLocalization({
		emotes = TextKeys.Emotes,
		details = TextKeys.DetailsButton,
		recommendations = TextKeys.Recommendations,
		shopForMore = TextKeys.ShopForMore,
	})
	local labels = React.useMemo(function()
		return { details = localization.details }
	end, { localization.details })
	local assetPickerStatus = getAssetPickerStatus(props.emotesLoading, props.emotesError)
	local v = assetPickerStatus ~= "ready" or props.useInternalScroll
	local header = React.createElement(View, {
		tag = {
			["auto-xy padding-x-xlarge"] = v,
			["auto-xy padding-x-xlarge padding-bottom-medium"] = not v,
		},
	}, {
		Title = React.createElement(SectionHeader, {
			title = localization.emotes,
			onBack = props.onTitleBack,
		}),
	})

	if assetPickerStatus ~= "ready" then
		return React.createElement(ScrollSection, {
			layoutOrder = props.layoutOrder,
			pinHeader = true,
			useInternalScroll = true,
			header = header,
		}, {
			OwnedEmotes = React.createElement(AssetPickerGrid, {
				status = assetPickerStatus,
				items = props.ownedEmoteItems,
				onRetry = props.onRetryEmotes,
				selectedId = props.selectedEmoteId,
				onSelect = props.onSelectEmote,
				onDetailsActivated = editProfileImageActions.onOpenEmoteDetails,
				tileSize = props.tileSize,
				containerWidth = props.containerWidth,
				layoutOrder = 1,
			}),
		})
	end

	local listFooterComponent
	if not props.hasMoreEmotes and not props.isLoadingMoreEmotes and not props.hasLoadMoreEmotesError then
		listFooterComponent = React.createElement(
			View,
			{ tag = "col size-full-0 auto-y padding-top-xlarge" },
			{
				Recommendations = React.createElement(AssetPickerGrid, {
					title = localization.recommendations,
					items = props.recommendedEmoteItems,
					selectedId = props.selectedEmoteId,
					onSelect = props.onSelectEmote,
					onDetailsActivated = editProfileImageActions.onOpenEmoteDetails,
					footerComponent = React.createElement(Button, {
						text = localization.shopForMore,
						variant = ButtonVariant.Standard,
						size = InputSize.Medium,
						fillBehavior = FillBehavior.Fill,
						onActivated = editProfileImageActions.onShopForMoreEmotes,
					}),
					tileSize = props.tileSize,
					containerWidth = props.containerWidth,
					layoutOrder = 2,
				}),
			}
		)
	end

	return React.createElement(View, {
		tag = {
			["col grow gap-medium size-full-0 padding-top-xlarge"] = v,
			["col grow size-full-0 padding-top-xlarge"] = not v,
		},
		LayoutOrder = props.layoutOrder,
	}, {
		Header = if v then header else nil,
		FeedContainer = React.createElement(View, {
			tag = "grow size-full-0",
			LayoutOrder = if v then 2 else 1,
		}, {
			Feed = React.createElement(VirtualizedFeedContainer, {
				items = props.ownedEmoteItems,
				selectedId = props.selectedEmoteId,
				onSelect = props.onSelectEmote,
				onDetailsActivated = editProfileImageActions.onOpenEmoteDetails,
				labels = labels,
				minTileSize = props.tileSize,
				initialContainerWidth = props.containerWidth,
				gap = tokens.Gap.Medium,
				horizontalPadding = tokens.Padding.XLarge,
				strokeInset = tokens.Padding.XSmall,
				onMoreItems = props.onMoreEmotes,
				hasMoreItems = props.hasMoreEmotes,
				isLoadingMore = props.isLoadingMoreEmotes,
				hasLoadMoreError = props.hasLoadMoreEmotesError,
				onRetryLoadMore = props.onMoreEmotes,
				listHeaderComponent = if v then nil else header,
				listFooterComponent = listFooterComponent,
			}),
		}),
	})
end

return ExpandedEmotesGridContent