local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local InputUi = require(parent.InputUi)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)

local useScreenSize = RobloxAppHooks.useScreenSize
local useTopBarHeight = RobloxAppHooks.useTopBarHeight
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local ProfileTopBar = require(ProfilePlatform.Components.ProfileTopBar)
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileScrollContext = require(ProfilePlatform.Contexts.ProfileScrollContext.useProfileScrollContext)
local useProfileCardWidth = require(ProfilePlatform.Hooks.useProfileCardWidth)
local hooksUseProfileCardWidth = require(parent.ProfilePlatformCommon).Hooks.useProfileCardWidth
local getPeekViewOpenHeightByProfileType = require(ProfilePlatform.Utils.getPeekViewOpenHeightByProfileType)
local getSafeAreaSize = InputUi.getSafeAreaSize
local useProfilePeekViewHeight = require(ProfilePlatform.Hooks.useProfilePeekViewHeight)
local useShouldShowContextualInformation = require(ProfilePlatform.Hooks.useShouldShowContextualInformation)
local Constants = require(ProfilePlatform.Common.Constants)
local Presence = require(ProfilePlatform.Rodux.Presence)
local convertPresenceEnum = require(ProfilePlatform.Utils.convertPresenceEnum)
local useEffectOnMount = RoactUtils.Hooks.useEffectOnMount
local Enums = require(ProfilePlatform.Common.Enums)

local ProfileModalView = require(script.Parent.ProfileModalView)
local ProfileFullView = require(script.Parent.ProfileFullView)
local ProfilePlatformPage = require(ProfilePlatform.Components.ProfilePlatformPage)
local ProfilePeekView = require(script.Parent.ProfilePeekView)
local isPeekViewStateFullyOpen = require(ProfilePlatform.Utils.isPeekViewStateFullyOpen)
local FFlagProfileInspectAvatarSlideIn = require(parent.SharedFlags).FFlagProfileInspectAvatarSlideIn
local FFlagProfileInspectAvatarShopChip = require(parent.SharedFlags).FFlagProfileInspectAvatarShopChip
local FFlagProfilePlatformNewProfileHeader = require(parent.SharedFlags).FFlagProfilePlatformNewProfileHeader
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk

local FFlagSwitchProfileWidthHookToSocialCommon = require(parent.SharedFlags).FFlagSwitchProfileWidthHookToSocialCommon
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId
local presenceStore = require(parent.DataHydration).Presence.PresenceStore.get()
local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane
local SplitPane = if FFlagEnableSplitPane then require(parent.SplitPane) else nil
local useSignalState = require(parent.SignalsReact).useSignalState

local v = { skipFetch = true }

local function ProfilePlatformViewAdaptor(_)
	local profileWrapperContext = useProfileWrapperContext()
	local profileScrollContext = useProfileScrollContext()
	local profileType = profileWrapperContext.profileType
	local previousView = profileWrapperContext.navigateTo.previousView
	local screenSize = useScreenSize()
	local topBarHeight = useTopBarHeight()
	local mountAsFullView = profileWrapperContext.mountAsFullView or false

	local navigateBack = React.useCallback(function()
		previousView(false)
	end, { previousView })

	local onClosed = React.useCallback(function()
		previousView(true)
	end, { previousView })

	local result = useSelector(function(p)
		return p.GlobalGuiInset
	end)

	local profileFormFactor = useProfileFormFactor()
	local isWide = profileFormFactor.formFactor == Enums.ProfileFormFactor.Wide

	local fillPane = false
	if FFlagEnableSplitPane then
		local store = SplitPane.SplitPaneStore.getStore()
		local signalState = useSignalState(store.getSupportPaneModeIfActive)
		fillPane = signalState ~= nil and SplitPane.SplitPaneVariant.getProfileSplitPaneEligibility(signalState) ~= nil
	end

	local renderContent = React.useCallback(function()
		return React.createElement(ProfilePlatformPage, {})
	end, {})

	local v2 = FFlagEnableSplitPane and fillPane

	local renderTopBar = React.useCallback(function()
		return React.createElement(ProfileTopBar, {
			navigateBack = navigateBack,
			transparentBackground = true,
			backgroundTransparency = nil,
			hideNavigationButton = if FFlagEnableSplitPane then v2 else nil,
		})
	end, if FFlagEnableSplitPane then { navigateBack, v2 } else {})

	local safeAreaSize = getSafeAreaSize(screenSize, result)

	local viewWidth
	if FFlagProfilePlatformNewProfileHeader then
		viewWidth = if FFlagSwitchProfileWidthHookToSocialCommon
			then hooksUseProfileCardWidth()
			else useProfileCardWidth(isWide)
	else
		viewWidth = math.min(safeAreaSize.X.Offset, Constants.MAXIMUM_CONTAINER_WIDTH)
	end

	local profilePeekViewHeight
	if FFlagProfilePlatformNewProfileHeader then
		local profileId = profileWrapperContext.profileId

		useEffectOnMount(function()
			presenceStore.RefreshPresenceByUserId(tostring(profileId))
		end)
		local getPresenceByUserId = useGetPresenceByUserId(profileId, v)
		local presenceEnum = convertPresenceEnum(
			getPresenceByUserId and getPresenceByUserId.userPresenceType or Presence.Enums.PresenceType.Offline,
			getPresenceByUserId and getPresenceByUserId.universeId ~= "" and tonumber(getPresenceByUserId.universeId)
				or nil
		)

		local shouldShowContextualInformation = useShouldShowContextualInformation(presenceEnum)
		profilePeekViewHeight = useProfilePeekViewHeight(viewWidth, shouldShowContextualInformation)
	end

	local height
	if FFlagProfilePlatformNewProfileHeader and profileType == Enums.ProfileTypes.User then
		height = profilePeekViewHeight
	else
		height = getPeekViewOpenHeightByProfileType(profileType)
	end

	local udim
	if height > safeAreaSize.Y.Offset - topBarHeight then
		udim = UDim.new(1, 0)
	else
		udim = UDim.new(0, height)
	end

	local isFullView = profileFormFactor.isFullView
	if isFullView then
		return React.createElement(ProfileFullView, {
			renderContent = renderContent,
			navigateBack = navigateBack,
		})
	end

	if isWide then
		return React.createElement(ProfileModalView, {
			renderContent = renderContent,
			renderTopBar = renderTopBar,
			topBarHeight = topBarHeight,
			viewWidth = viewWidth,
			fillPane = fillPane,
			navigateBack = navigateBack,
		})
	end

	return React.createElement(ProfilePeekView, {
		bottomDockedContainerHeight = 0,
		briefViewContentHeight = udim,
		contentSlot = renderContent(),
		fullViewContentHeight = UDim.new(1, 0),
		mountAsFullView = mountAsFullView,
		onClosed = onClosed,
		onViewStateChanged = if FFlagProfileInspectAvatarSlideIn or FFlagProfileInspectAvatarShopChip or FFlagProfilePlatformSeededPymk
			then function(peekViewState)
				if FFlagProfileInspectAvatarSlideIn or FFlagProfileInspectAvatarShopChip then
					profileScrollContext.setIsPeekViewFullyOpen(
						isPeekViewStateFullyOpen(peekViewState)
					)
				end
				if FFlagProfilePlatformSeededPymk and profileScrollContext.setPeekViewState then
					profileScrollContext.setPeekViewState(peekViewState)
				end
			end
			else nil,

		peekViewState = if FFlagProfilePlatformSeededPymk then profileScrollContext.peekViewState else nil,
		topBarHeight = topBarHeight,
		topBarSlot = renderTopBar(),
		viewWidth = UDim.new(0, safeAreaSize.X.Offset),
		transitionPercentCallback = function(peekViewOpenPercent: number)
			profileScrollContext.setPeekViewOpenPercent(peekViewOpenPercent)
		end,
		profileType = if FFlagProfilePlatformNewProfileHeader then profileType else nil,
	})
end

return ProfilePlatformViewAdaptor