local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local PeekView = require(parent.PeekView)
local RoactUtils = require(parent.RoactUtils)
local NavigationRodux = require(parent.NavigationRodux)
local Foundation = require(parent.Foundation)
local InputUi = require(parent.InputUi)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useNavigationProps = require(parent.RobloxAppNavigation).useNavigationProps
local SharedFlags = require(parent.SharedFlags)
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local Enums = require(ProfilePlatform.Common.Enums)
local Constants = require(ProfilePlatform.Common.Constants)
local useProfileCardWidth = require(ProfilePlatform.Hooks.useProfileCardWidth)
local hooksUseProfileCardWidth = require(parent.ProfilePlatformCommon).Hooks.useProfileCardWidth
local useLocalization = require(parent.Localization).Hooks.useLocalization
local TextKeys = require(ProfilePlatform.Common.TextKeys)

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local NavigateBack = NavigationRodux.Thunks.NavigateBack
local useScreenSize = RobloxAppHooks.useScreenSize
local useTopBarHeight = RobloxAppHooks.useTopBarHeight
local getSafeAreaSize = InputUi.getSafeAreaSize
local PeekViewWithTopBar = PeekView.PeekViewWithTopBar
local PeekViewState = PeekView.PeekViewState
local FFlagProfilePlatformNewProfileHeader = SharedFlags.FFlagProfilePlatformNewProfileHeader
local FFlagSwitchProfileWidthHookToSocialCommon = SharedFlags.FFlagSwitchProfileWidthHookToSocialCommon
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch
local FFlagProfileAboutDetailsUseSheet = SharedFlags.FFlagProfileAboutDetailsUseSheet
local FFlagEnableSplitPane = SharedFlags.FFlagEnableSplitPane
local FFlagEnableGroupHeader = SharedFlags.FFlagEnableGroupHeader
local FFlagTrustedFriendStarEnabled = SharedFlags.FFlagTrustedFriendStarEnabled
local splitPaneStore = if FFlagEnableSplitPane then require(parent.SplitPane).SplitPaneStore else nil
local useSignalState = if FFlagEnableSplitPane then require(parent.SignalsReact).useSignalState else nil

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local IconButton = Foundation.IconButton
local View = Foundation.View
local Text = Foundation.Text
local Sheet = Foundation.Sheet
local OverlayProvider = Foundation.OverlayProvider
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local snapPoints = { 0.55, 1 }

local v = {
	position = UDim2.fromScale(0, 0),
	size = UDim2.fromScale(1, 1),
	anchorPoint = Vector2.new(0, 0),
}

local function AboutDetailsSheetLegacy(_)
	local udim = UDim.new(0.55, 0)
	local topBarHeight = useTopBarHeight()
	local dispatch = useDispatch()
	local profileFormFactor = useProfileFormFactor()
	local isWide = profileFormFactor.formFactor == Enums.ProfileFormFactor.Wide

	local signalState =
		if FFlagEnableSplitPane then useSignalState(splitPaneStore.getStore().getIsSplitEnabled) else false

	local screenSize = useScreenSize()
	local result = useSelector(function(p)
		return p.GlobalGuiInset
	end)
	local yOffset = useSelector(function(p)
		return p.TopBar.statusBarHeight
	end)

	local safeAreaSize = getSafeAreaSize(screenSize, result)

	local v2
	if FFlagProfilePlatformNewProfileHeader then
		v2 = if FFlagSwitchProfileWidthHookToSocialCommon
			then hooksUseProfileCardWidth()
			else useProfileCardWidth(isWide)
	else
		v2 = math.min(safeAreaSize.X.Offset, Constants.MAXIMUM_CONTAINER_WIDTH)
	end
	local xScale = v2 / safeAreaSize.X.Offset

	local callback = React.useCallback(function()
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.back(true)
		else
			dispatch(NavigateBack(true))
		end
	end, { dispatch })

	local onActivated = React.useCallback(function()
		callback()
	end, { callback })

	local onViewStateChanged = React.useCallback(function(p, _, _)
		if p == PeekViewState.Closed then
			callback()
		end
	end, { callback })

	local navigationProps = useNavigationProps(function(_, p)
		return { sections = p.sections }
	end)
	local sections = navigationProps.sections or {}

	local v3 = {
		position = UDim2.fromScale(1, 0),
		size = UDim2.fromScale(xScale, 1),
		anchorPoint = Vector2.new(1, 0),
	}

	local result2 = React.useMemo(function()
		if FFlagEnableSplitPane and signalState then
			return v
		elseif isWide then
			return v3
		end
		return v
	end, { profileFormFactor.formFactor, signalState })

	return React.createElement(View, {
		Size = result2.size,
		Position = result2.position,
		AnchorPoint = result2.anchorPoint,
	}, {
		AboutDetailsSheet = React.createElement(PeekViewWithTopBar, {
			briefViewContentHeight = udim,
			fullViewContentHeight = UDim.new(1, -topBarHeight),
			onViewStateChanged = onViewStateChanged,
			topBarHeight = topBarHeight,
			topBarSlot = React.createElement(View, {
				tag = "bg-surface-100",
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(0, 0, 0, topBarHeight),
				Active = true,
				BorderSizePixel = 0,
			}, {
				LeftNavigationButton = React.createElement(IconButton, {
					Position = UDim2.new(0, 15, 0, yOffset),
					BackgroundTransparency = 1,
					onActivated = onActivated,
					icon = "icons/navigation/close",
				}),
			}),
			contentSlot = React.createElement(View, {
				Size = UDim2.new(1, 0, 1, -topBarHeight),
				tag = "auto-y align-x-center col padding-bottom-large",
			}, {
				Contents = React.createElement(View, {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					tag = "align-x-center col padding-x-xlarge gap-xlarge padding-top-large padding-bottom-large",
				}, {
					ContentSections = React.createElement(React.Fragment, {}, sections),
				}),
			}),
		}),
	})
end

local function AboutDetailsSheetFoundation(_)
	local dispatch = useDispatch()

	local signalState
	if FFlagEnableSplitPane then
		signalState = useSignalState(splitPaneStore.getStore().getIsSplitEnabled)
	else
		signalState = false
	end

	local onClose = React.useCallback(function()
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.back(true)
		else
			dispatch(NavigateBack(true))
		end
	end, { dispatch })

	local eventHandlers = if FFlagEnableGroupHeader
		then React.useMemo(function()
			local byNavigateBack = {}
			byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onClose()
					object:cancel()
				end),
			}
			return byNavigateBack
		end, { onClose })
		else nil

	local focusRoot
	if FFlagEnableGroupHeader then
		focusRoot = useFocusRoot({
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
			eventMap = eventMap,
			eventHandlers = eventHandlers,
			isAutoFocusRoot = true,
			shouldRestoreFocus = false,
		})
	end

	local navigationProps = useNavigationProps(function(_, data)
		return {
			sections = data.sections,
			profileName = data.profileName,
			coversScreen = if FFlagEnableGroupHeader then data.coversScreen else nil,
		}
	end)
	local sections = navigationProps.sections or {}
	local profileName = navigationProps.profileName

	local state, ref = React.useState(nil)
	local localization = useLocalization({
		about = TextKeys.About,
		aboutHeading = { TextKeys.AboutDetailsHeading, name = profileName or "" },
	})

	local gui = state
	local flag = state ~= nil

	if FFlagEnableSplitPane and signalState or FFlagEnableGroupHeader and navigationProps.coversScreen == true then
		gui = nil
		flag = true
	end

	return React.createElement(View, {
		ref = ref,
		Size = UDim2.fromScale(1, 1),
	}, {
		Overlay = flag and React.createElement(
			OverlayProvider,
			{
				gui = gui,
				DisplayOrder = if FFlagTrustedFriendStarEnabled and gui == nil then 2147483646 else nil,
			},
			{
				AboutSheet = React.createElement(Sheet.Root, {
					ref = if FFlagEnableGroupHeader and navigationProps.coversScreen == true then focusRoot else nil,

					onClose = onClose,
					isOpen = true,
					preferCenterSheet = true,
					snapPoints = snapPoints,
					defaultSnapPointIndex = 1,
				}, {
					Header = React.createElement(
						Sheet.Header,
						{ hasCloseAffordance = true },
						{
							HeaderContent = React.createElement(Text, {
								LayoutOrder = 1,
								tag = "size-full-0 auto-y text-heading-small text-align-x-left",
								Text = if profileName then localization.aboutHeading else localization.about,
							}),
						}
					),
					Content = React.createElement(Sheet.Content, nil, {
						Contents = React.createElement(View, {
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							tag = "col align-x-center gap-xlarge padding-bottom-large",
						}, {
							ContentSections = React.createElement(React.Fragment, {}, sections),
						}),
					}),
				}),
			}
		) or nil,
	})
end

local function AboutDetailsSheet(p)
	if FFlagProfileAboutDetailsUseSheet then
		return AboutDetailsSheetFoundation(p)
	end
	return AboutDetailsSheetLegacy(p)
end

return AboutDetailsSheet