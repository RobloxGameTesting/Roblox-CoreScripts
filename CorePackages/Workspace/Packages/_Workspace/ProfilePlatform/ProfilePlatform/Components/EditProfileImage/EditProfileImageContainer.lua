local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local RoactUtils = require(parent.RoactUtils)
local NavigationRodux = require(parent.NavigationRodux)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AvatarExperienceProfilePictureEditor = require(parent.AvatarExperienceProfilePictureEditor)
local EditProfileImage = AvatarExperienceProfilePictureEditor.EditProfileImage
local Enums = AvatarExperienceProfilePictureEditor.Enums
local closeProfilePictureEditor = AvatarExperienceProfilePictureEditor.closeProfilePictureEditor
local showEditProfileImageToast = AvatarExperienceProfilePictureEditor.showEditProfileImageToast
local Enums2 = require(ProfilePlatform.Common.Enums)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local FFlagEditProfileImageR15UpgradePrompt = require(parent.SharedFlags).FFlagEditProfileImageR15UpgradePrompt
local FFlagEditProfileFramesEnabled = require(parent.SharedFlags).FFlagEditProfileFramesEnabled
local fFlagEditProfileFramesImpression = require(parent.EditProfile).Flags.FFlagEditProfileFramesImpression
local FFlagSignalsNavP3hMisc = require(parent.SharedFlags).FFlagSignalsNavP3hMisc
local FFlagProfilePlatformExitStandaloneEditor = require(parent.SharedFlags).FFlagProfilePlatformExitStandaloneEditor
local FFlagSplitPaneProfileEditFillPane = require(parent.SharedFlags).FFlagSplitPaneProfileEditFillPane
local SplitPane = if FFlagSplitPaneProfileEditFillPane then require(parent.SplitPane) else nil

local useReportFramesImpression = require(ProfilePlatform.Hooks.useReportFramesImpression)

local View = Foundation.View
local useScreenSize = RobloxAppHooks.useScreenSize
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState
local Signals = require(parent.Signals)
local Selectors = NavigationRodux.Selectors
local GetLegacyNavigationStore = NavigationRodux.GetLegacyNavigationStore
local AppPage = RobloxAppEnums.AppPage

local defineFastFlag = game:DefineFastFlag("AXEditProfileImageFillCardHeight", false)

local function isAppItemDetailsPage(p: string): boolean -- 2 equivalent calls inferred from this helper
	return p == AppPage.AvatarExperienceWrapper or p == AppPage.AvatarExperienceWrapperTransparent
end

local function EditProfileImageContainer(props)
	local profileWrapperContext = useProfileWrapperContext()
	local renderRecommendedEmotePurchaseFooter = profileWrapperContext.renderRecommendedEmotePurchaseFooter
	assert(renderRecommendedEmotePurchaseFooter, "Edit Profile Image requires a host purchase-footer renderer")
	local screenSize = useScreenSize()
	local result = useSelector(function(p)
		return p.GlobalGuiInset
	end)

	local v = if FFlagSignalsNavP3hMisc
		then useSignalState((React.useMemo(function()
			return Signals.createComputed(function(p)
				return isAppItemDetailsPage(GetLegacyNavigationStore(false).getCurrentPageName(p)) -- inferred equivalent call
			end)
		end, {})))
		else isAppItemDetailsPage(useSelector(Selectors.selectCurrentPageName)) -- inferred equivalent call

	local dispatch = useDispatch()
	local xOffset = math.max(0, screenSize.X - result.left - result.right)

	local flag = false
	local vector2
	if FFlagSplitPaneProfileEditFillPane then
		local store = SplitPane.SplitPaneStore.getStore()
		local signalState = useSignalState(store.getSupportPaneModeIfActive)
		local signalState2 = useSignalState(store.getSupportWidthFraction)
		flag = signalState ~= nil and SplitPane.SplitPaneVariant.getProfileSplitPaneEligibility(signalState) ~= nil
		if flag then
			local x
			if signalState == SplitPane.SupportPaneMode.Expanded then
				x = xOffset
			else
				x = screenSize.X * signalState2
			end
			vector2 = Vector2.new(x, screenSize.Y)
		end
	end

	local closeProfileRoute =
		if FFlagProfilePlatformExitStandaloneEditor then profileWrapperContext.navigateTo.closeProfileRoute else nil

	local onClose = React.useCallback(function()
		if closeProfileRoute then
			closeProfileRoute()
		else
			closeProfilePictureEditor(props.navigation)
		end
	end, { props.navigation, closeProfileRoute })

	local onSaveSuccess = React.useCallback(function()
		showEditProfileImageToast.showSaveSuccessToast(dispatch)
		onClose()
	end, { dispatch, onClose })

	local onOpenEmoteDetails = React.useCallback(function(p: string)
		local navigateTo = profileWrapperContext.navigateTo

		local v = { mountAnimation = true }
		if navigateTo.itemOrBundleDetails then
			navigateTo.itemOrBundleDetails(p, Enums2.ItemTypes.Asset, v)
		else
			navigateTo.itemDetails(p, v)
		end
	end, { profileWrapperContext.navigateTo })

	local onPrepareRecommendedEmotePurchase = React.useCallback(function(p: string)
		local preparePurchaseItem = profileWrapperContext.navigateTo.preparePurchaseItem
		if preparePurchaseItem then
			preparePurchaseItem(p, Enums2.ItemTypes.Asset)
		end
	end, { profileWrapperContext.navigateTo })

	local onShopForMoreEmotes = React.useCallback(function()
		local shopForMoreEmotes = profileWrapperContext.navigateTo.shopForMoreEmotes
		if shopForMoreEmotes then
			shopForMoreEmotes()
		end
	end, { profileWrapperContext.navigateTo })

	local onPromptR15Upgrade
	if FFlagEditProfileImageR15UpgradePrompt then
		onPromptR15Upgrade = React.useCallback(function(callback)
			local promptR15Upgrade = profileWrapperContext.navigateTo.promptR15Upgrade
			if promptR15Upgrade then
				promptR15Upgrade(callback)
			end
		end, { profileWrapperContext.navigateTo })
	end

	if fFlagEditProfileFramesImpression and FFlagEditProfileFramesEnabled then
		useReportFramesImpression()
	end

	local mode
	if props.navigation.getParam then
		mode = props.navigation.getParam("mode", Enums.EditProfileImageMode.Default)
	else
		mode = Enums.EditProfileImageMode.Default
	end

	return React.createElement(View, {
		Size = if FFlagSplitPaneProfileEditFillPane and flag then UDim2.fromScale(1, 1)
			elseif defineFastFlag then UDim2.new(0, xOffset, 1, 0)
			else UDim2.fromOffset(xOffset, screenSize.Y),
		padding = { bottom = UDim.new(0, result.bottom) },
		tag = "bg-surface-0",
	}, {
		Content = React.createElement(
			View,
			{ tag = "size-full-full" },
			{
				EditProfileImage = React.createElement(EditProfileImage, {
					mode = mode,
					onClose = onClose,
					onSaveSuccess = onSaveSuccess,
					onOpenEmoteDetails = onOpenEmoteDetails,
					onPrepareRecommendedEmotePurchase = onPrepareRecommendedEmotePurchase,
					onShopForMoreEmotes = onShopForMoreEmotes,
					onPromptR15Upgrade = onPromptR15Upgrade,
					accountRigType =
						if FFlagEditProfileImageR15UpgradePrompt then profileWrapperContext.accountRigType else nil,

					renderRecommendedEmotePurchaseFooter = renderRecommendedEmotePurchaseFooter,
					containerSize = if FFlagSplitPaneProfileEditFillPane and flag then vector2 else nil,
				}),
			}
		),

		DetailsInputBlocker = if v
			then React.createElement(View, {
				tag = "position-top-left size-full",
				ZIndex = 10,
				Active = true,
			})
			else nil,
	})
end

return EditProfileImageContainer