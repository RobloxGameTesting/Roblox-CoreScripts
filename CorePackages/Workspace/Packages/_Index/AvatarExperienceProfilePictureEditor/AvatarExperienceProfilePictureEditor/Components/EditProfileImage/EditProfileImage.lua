local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local ScrollView = Foundation.ScrollView
local Visibility = Foundation.Enums.Visibility
local IconButton = Foundation.IconButton
local Text = Foundation.Text
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local FocusNavigatorWrapper = require(script.Parent.FocusNavigatorWrapper)
local CombinedCarouselsContent = require(script.Parent.CombinedCarouselsContent)
local ExpandedEmotesGridContent = require(script.Parent.ExpandedEmotesGridContent)
local AssetGridScrollSection = require(script.Parent.AssetGridScrollSection)
local EditProfileImageFooter = require(script.Parent.EditProfileImageFooter)
local EditProfileImageActionsContext = require(AvatarExperienceProfilePictureEditor.Context.EditProfileImageActionsContext)
local useGuiInset = require(AvatarExperienceProfilePictureEditor.Hooks.useGuiInset).useGuiInset

local useEditProfileImageLayout = require(AvatarExperienceProfilePictureEditor.Hooks.useEditProfileImageLayout).useEditProfileImageLayout
local useEditProfileImageViewModel = require(AvatarExperienceProfilePictureEditor.Hooks.useEditProfileImageViewModel)
local FramesPlusUpsellBar = require(script.Parent.FramesPlusUpsellBar)
local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local RobloxPlusUpsellBanner = RobloxSubscriptionPurchaseApp.Components.RobloxPlusUpsellBanner
local FFlagProfileFramesUpsellFreeTrial = require(AvatarExperienceProfilePictureEditor.Flags.FFlagProfileFramesUpsellFreeTrial)
local RotatableAvatarPreview = require(script.Parent.RotatableAvatarPreview)
local Enums = require(AvatarExperienceProfilePictureEditor.Common.Enums)
local Constants = require(AvatarExperienceProfilePictureEditor.Constants)
local TextKeys = require(AvatarExperienceProfilePictureEditor.Common.TextKeys)
local SharedFlags = require(parent.SharedFlags)
local FFlagAXEnableProfileTab = SharedFlags.FFlagAXEnableProfileTab
local FFlagSplitPaneProfileEditFillPane = SharedFlags.FFlagSplitPaneProfileEditFillPane
local FFlagEditProfileImageR15UpgradePrompt = SharedFlags.FFlagEditProfileImageR15UpgradePrompt
local EditProfileImageAnalytics = require(AvatarExperienceProfilePictureEditor.Analytics.EditProfileImageAnalytics)

local function renderFramesPlusUpsellBanner(props)
	return React.createElement(FramesPlusUpsellBar, {
		layoutOrder = props.LayoutOrder,
		actionText = props.actionText,
		onSubscribeActivated = props.onActivated,
	})
end

local function createSplitLayout(props, yOffset: number)
	local options = React.createElement(
		View,
		{
			tag = "col grow size-full-0",
			LayoutOrder = 2,
		},
		{ [props.activeView] = props.options }
	)

	return {
		Preview = React.createElement(View, {
			tag = "align-x-center position-top-right anchor-top-right",
			Size = UDim2.new(1 - Constants.SplitControlsPaneWidthScale, 0, 0, yOffset),
			ZIndex = 0,
		}, { AvatarPreview = props.avatarPreview }),
		LeftPane = React.createElement(View, {
			tag = "col size-full-full bg-surface-0",
			Size = UDim2.fromScale(Constants.SplitControlsPaneWidthScale, 1),
			LayoutOrder = 1,
			ZIndex = 1,
		}, {
			Header = props.header,
			Options = options,
			Footer = props.footer,
		}),
		CloseButton = if not props.header then props.closeButton else nil,
	}
end

local function createStackedLayout(props, xOffset: number, yOffset: number)
	return {
		StackedContent = React.createElement(
			View,
			{ tag = "col size-full-full" },
			{
				TitleHeader = props.header,
				Preview = React.createElement(
					View,
					{ tag = "col gap-medium size-full-0 auto-y", LayoutOrder = 2 },
					{
						ProfilePhotoRow = React.createElement(
							View,
							{ tag = "align-x-center size-full-0 auto-y", LayoutOrder = 1 },
							{
								PreviewClipHost = React.createElement("Frame", {
									Size = UDim2.fromOffset(xOffset, yOffset),
									BackgroundTransparency = 1,
									BorderSizePixel = 0,
									ClipsDescendants = true,
								}, { AvatarPreview = props.avatarPreview }),
							}
						),
					}
				),
				ScrollBody = if props.activeView == "emotes"
					then React.createElement(
						View,
						{ testId = "virtualized-emotes-body", tag = "col grow size-full-0", LayoutOrder = 3 },
						{ Emotes = props.options }
					)
					else React.createElement(ScrollView, {
						testId = "portrait-scroll-body",
						tag = "grow size-full-0",
						LayoutOrder = 3,
						selection = { Selectable = false },
						scroll = {
							ScrollingDirection = Enum.ScrollingDirection.Y,
							AutomaticCanvasSize = Enum.AutomaticSize.Y,
							CanvasSize = UDim2.fromScale(0, 0),
							scrollBarVisibility = Visibility.Auto,
						},
					}, {
						Content = React.createElement(
							View,
							{ tag = "col size-full-0 auto-y" },
							{ [props.activeView] = props.options }
						),
					}),
				Footer = props.footer,
			}
		),
		CloseButton = props.closeButton,
	}
end

local function EditProfileImageBody(props)
	local tokens = useTokens()
	local guiInset = useGuiInset()
	local v = { editProfilePicture = TextKeys.EditProfilePicture }
	if FFlagProfileFramesUpsellFreeTrial then
		v.profileFramesUnlockBanner = TextKeys.ProfileFramesUnlockBanner
		v.subscribe = TextKeys.Subscribe
		v.tryItForFree = TextKeys.TryItForFree
	end
	local localization = useLocalization(v)
	local showCloseButton = props.showCloseButton ~= false

	local editProfileImageLayout = useEditProfileImageLayout({
		guiInset = guiInset,
		containerSize = if FFlagSplitPaneProfileEditFillPane then props.containerSize else nil,
	})
	local cutoutFieldOfViewDeg = editProfileImageLayout.cutoutFieldOfViewDeg

	local editProfileImageViewModel = useEditProfileImageViewModel({
		mode = props.mode,
		initialFrameAssetId = props.initialFrameAssetId,
		initialFrameSelectionRequestId = props.initialFrameSelectionRequestId,
		onClose = props.onClose,
		onSaveSuccess = props.onSaveSuccess,
		cutoutFieldOfViewDeg = cutoutFieldOfViewDeg,
	})
	local navigation = editProfileImageViewModel.navigation
	local emotes = editProfileImageViewModel.emotes
	local frames = editProfileImageViewModel.frames
	local preview = editProfileImageViewModel.preview
	local footer = editProfileImageViewModel.footer

	local activeView = navigation.activeView
	local onSelectEmote = emotes.onSelect
	if FFlagEditProfileImageR15UpgradePrompt then
		local accountRigType = props.accountRigType
		onSelectEmote = React.useCallback(
			function(selectedEmoteId: string)
				local onPromptR15Upgrade = props.onPromptR15Upgrade

				if
					accountRigType == Enum.HumanoidRigType.R6
					and selectedEmoteId ~= emotes.selectedEmoteId
					and onPromptR15Upgrade
				then
					onPromptR15Upgrade(function()
						emotes.onSelect(selectedEmoteId)
					end)
					return
				end
				emotes.onSelect(selectedEmoteId)
			end,
			{
				accountRigType,
				emotes.selectedEmoteId,
				emotes.onSelect,
				props.onPromptR15Upgrade,
			}
		)
	end

	React.useEffect(function()
		EditProfileImageAnalytics.logPageView({ mode = props.mode })
	end, { props.mode })

	local onActivated = React.useCallback(function()
		EditProfileImageAnalytics.logClose({
			mode = props.mode,
			activeView = activeView,
		})
		navigation.onLeaveScreen()
	end, { props.mode, activeView, navigation.onLeaveScreen })

	local isFramesOnly = props.mode == Enums.EditProfileImageMode.FramesOnly

	local element = if frames.shouldShowUpsell
		then (if FFlagProfileFramesUpsellFreeTrial then React.createElement(RobloxPlusUpsellBanner, {
			message = localization.profileFramesUnlockBanner,
			subscribeText = localization.subscribe,
			freeTrialText = localization.tryItForFree,
			onActivated = function()
				frames.onOpenSubscriptionUpsell("banner")
			end,
			showPlusIcon = true,
			testId = "FramesPlusUpsellBar",
			renderBanner = renderFramesPlusUpsellBanner,
		}) else React.createElement(FramesPlusUpsellBar, {
			onSubscribeActivated = function()
				frames.onOpenSubscriptionUpsell("banner")
			end,
		}))
		else nil

	local cutoutTopOffset = editProfileImageLayout.cutoutTopOffset
	local cutoutSize = editProfileImageLayout.cutoutSize
	local previewHeight = editProfileImageLayout.previewHeight
	local visiblePreviewHeight = editProfileImageLayout.visiblePreviewHeight
	local previewWidth = editProfileImageLayout.previewWidth
	local isSplit = editProfileImageLayout.mode == "split"

	local containerWidth
	if isSplit then
		containerWidth = math.floor(editProfileImageLayout.safeWidth * Constants.SplitControlsPaneWidthScale + 0.5)
	else
		containerWidth = editProfileImageLayout.safeWidth
	end
	local closeButtonTopOffset = editProfileImageLayout.closeButtonTopOffset

	local onTitleBack = if isFramesOnly then (if isSplit then onActivated else nil) else navigation.onTitleBack

	local options
	if activeView == "frames" then
		options = if frames.show
			then React.createElement(AssetGridScrollSection, {
				title = frames.localizedTitle,
				titleLeadingIconName = IconName.RobloxPlus,
				onTitleBack = onTitleBack,
				layoutOrder = 3,
				useInternalScroll = isSplit,
				gridProps = {
					items = frames.items,
					isLoading = frames.isLoading,
					hasError = frames.hasError,
					onRetry = frames.onRetry,
					bannerComponent = element,
					selectedId = frames.selectedFrameId,
					onSelect = frames.onSelect,
					tileSize = 96,
					containerWidth = containerWidth,
				},
			})
			else React.createElement(View, { tag = "size-full-0", LayoutOrder = 3 })
	elseif activeView == "emotes" then
		options = React.createElement(ExpandedEmotesGridContent, {
			layoutOrder = 3,
			tileSize = 96,
			containerWidth = containerWidth,
			onTitleBack = onTitleBack,
			useInternalScroll = isSplit,
			ownedEmoteItems = emotes.ownedItems,
			recommendedEmoteItems = emotes.recommendedItems,
			emotesLoading = emotes.isLoading,
			emotesError = emotes.hasError,
			hasMoreEmotes = emotes.hasMore,
			isLoadingMoreEmotes = emotes.isLoadingMore,
			hasLoadMoreEmotesError = emotes.hasLoadMoreError,
			onMoreEmotes = emotes.onMore,
			onRetryEmotes = emotes.onRetry,
			selectedEmoteId = emotes.selectedEmoteId,
			onSelectEmote = onSelectEmote,
		})
	else
		options = React.createElement(CombinedCarouselsContent, {
			layoutOrder = 3,
			tileSize = 96,
			showFrames = frames.show,
			useInternalScroll = isSplit,
			emoteItems = emotes.items,
			emotesLoading = emotes.isLoading,
			emotesError = emotes.hasError,
			onRetryEmotes = emotes.onRetry,
			selectedEmoteId = emotes.selectedEmoteId,
			onSelectEmote = onSelectEmote,
			onExpandEmotes = navigation.onExpandEmotes,
			frameItems = frames.items,
			framesLoading = frames.isLoading,
			framesError = frames.hasError,
			onRetryFrames = frames.onRetry,
			selectedFrameId = frames.selectedFrameId,
			onSelectFrame = frames.onSelect,
			onExpandFrames = navigation.onExpandFrames,
			framesBannerComponent = element,
		})
	end

	local footer2 = React.createElement(EditProfileImageFooter, {
		footerCta = footer.cta,
		isSaving = footer.isSaving,
		localizedSubscribeLabel = footer.subscribeLabel,
		localizedSaveLabel = footer.saveLabel,
		selectedEmoteId = emotes.selectedEmoteId,
		layoutOrder = 4,
		onSave = footer.onSave,
		onOpenProfileFramesSubscriptionUpsell = frames.onOpenSubscriptionUpsell,
		renderRecommendedEmotePurchaseFooter = props.renderRecommendedEmotePurchaseFooter,
	})

	local avatarPreview = React.createElement(RotatableAvatarPreview, {
		userId = preview.localUserId or "",
		width = previewWidth,
		height = previewHeight,
		fillContainer = false,
		cutoutSize = cutoutSize,
		cutoutTopOffset = cutoutTopOffset,
		isCameraControlBarDisabled = not isSplit,
		fieldOfViewDeg = Constants.CameraFieldOfViewDeg,
		fieldOfViewForDistanceScaleDeg = cutoutFieldOfViewDeg,
		distanceScale = preview.distanceScale,

		committedYRotDeg = preview.yRotDeg,
		emoteAssetId = emotes.selectedEmoteId,
		rigTypeOverride = if FFlagEditProfileImageR15UpgradePrompt then props.accountRigType else nil,
		frameImage = frames.selectedImage,
		onYRotDegChanged = preview.onYRotDegChanged,
		onDistanceScaleChanged = preview.onDistanceScaleChanged,
	})

	local flag = not isFramesOnly and not navigation.onTitleBack
	local v2 = showCloseButton and not isSplit and (flag or isFramesOnly)

	local button = React.createElement(IconButton, {
		icon = if isFramesOnly then IconName.ChevronLargeLeft else IconName.X,
		size = IconSize.Medium,
		variant = ButtonVariant.Utility,
		isCircular = true,
		onActivated = onActivated,
	})

	local closeButton
	if v2 then
		closeButton = React.createElement(View, {
			tag = "position-top-left auto-xy",
			Position = if isSplit then UDim2.fromScale(Constants.SplitControlsPaneWidthScale, 0) else nil,
			ref = navigation.closeButtonRef,
			padding = {
				top = UDim.new(0, closeButtonTopOffset),
				left = UDim.new(0, tokens.Padding.XLarge),
			},
			ZIndex = 10,
		}, { Button = button })
	end

	local headerBar = Foundation.HeaderBar

	local header
	if isSplit and flag and showCloseButton then
		header = React.createElement(View, {
			tag = "size-full-0 auto-y",
			LayoutOrder = 1,
			ref = navigation.closeButtonRef,
		}, {
			Bar = React.createElement(headerBar.Root, nil, {
				Leading = React.createElement(headerBar.Leading, nil, {
					Actions = React.createElement(headerBar.Actions, {
						actions = {
							{
								id = "close",
								icon = IconName.X,
								onActivated = onActivated,
							},
						},
					}),
					Title = React.createElement(Text, {
						Text = localization.editProfilePicture,
						tag = "auto-xy text-heading-small content-emphasis",
					}),
				}),
			}),
		})
	end

	local props2 = {
		activeView = activeView,
		avatarPreview = avatarPreview,
		closeButton = closeButton,
		header = header,
		footer = footer2,
		options = options,
	}

	local layout
	if isSplit then
		layout = createSplitLayout(props2, previewHeight)
	else
		layout = createStackedLayout(props2, previewWidth, visiblePreviewHeight)
	end

	return React.createElement(FocusNavigatorWrapper, { onClose = navigation.onBack }, {
		NavigationEvents = React.createElement(RoactNavigation.NavigationEvents, {
			onDidFocus = navigation.onDidFocus,
		}),
		Root = React.createElement(
			View,
			{
				tag = if FFlagAXEnableProfileTab
					then {
						["bg-surface-0"] = not isSplit,
						["size-full-full"] = true,
					}
					else isSplit and "size-full-full" or "size-full-full bg-surface-0",
			},
			layout
		),
	})
end

local function EditProfileImage(props)
	local value = React.useMemo(
		function()
			return {
				onOpenEmoteDetails = props.onOpenEmoteDetails,
				onPrepareRecommendedEmotePurchase = props.onPrepareRecommendedEmotePurchase,
				onShopForMoreEmotes = props.onShopForMoreEmotes,
			}
		end,
		{
			props.onOpenEmoteDetails,
			props.onPrepareRecommendedEmotePurchase,
			props.onShopForMoreEmotes,
		}
	)

	return React.createElement(
		EditProfileImageActionsContext.Provider,
		{ value = value },
		React.createElement(EditProfileImageBody, {
			mode = props.mode,
			initialFrameAssetId = props.initialFrameAssetId,
			initialFrameSelectionRequestId = props.initialFrameSelectionRequestId,
			showCloseButton = props.showCloseButton,
			onClose = props.onClose,
			onSaveSuccess = props.onSaveSuccess,
			onPromptR15Upgrade = props.onPromptR15Upgrade,
			accountRigType = props.accountRigType,
			renderRecommendedEmotePurchaseFooter = props.renderRecommendedEmotePurchaseFooter,
			containerSize = if FFlagSplitPaneProfileEditFillPane then props.containerSize else nil,
		})
	)
end

return EditProfileImage