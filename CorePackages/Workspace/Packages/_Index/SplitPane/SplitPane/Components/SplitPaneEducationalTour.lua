local GuiService = game:GetService("GuiService")

local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Responsive = require(parent.Responsive)
local AppSplitView = require(parent.AppSplitView)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useSignalState = require(parent.SignalsReact).useSignalState
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useIsTvRemoteDevice = require(parent.RoactUtils).Hooks.useIsTvRemoteDevice

local FFlagSplitPaneMicroGamepadPointerControls = require(parent.SharedFlags).FFlagSplitPaneMicroGamepadPointerControls
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local SplitPaneEducationalTourSteps = require(script.Parent.SplitPaneEducationalTourSteps)
local getSplitPaneEducationalTourPresentation = require(script.Parent.getSplitPaneEducationalTourPresentation)
local getSplitPaneEducationalTourInputLayout = require(script.Parent.getSplitPaneEducationalTourInputLayout)
local useTrackedRect = require(script.Parent.useTrackedRect)
local getSplitPaneEducationalTourTooltipModel = require(script.Parent.getSplitPaneEducationalTourTooltipModel)
local useSplitPaneEducationalTourLifecycle = require(script.Parent.useSplitPaneEducationalTourLifecycle)
local SplitPaneEducationalTourView = require(script.Parent.SplitPaneEducationalTourView)

local FFlagDebugSplitPaneEducationalTourAutoStart = require(script.Parent.Parent.Flags.FFlagDebugSplitPaneEducationalTourAutoStart)

local FIntSplitPaneEducationalTourStartDelayMs = require(script.Parent.Parent.Flags.FIntSplitPaneEducationalTourStartDelayMs)

local FFlagSplitPaneEducationalTourPreloadVideos = require(script.Parent.Parent.Flags.FFlagSplitPaneEducationalTourPreloadVideos)

local useSplitPaneEducationalTourVideoPreload = if FFlagSplitPaneEducationalTourPreloadVideos
	then require(script.Parent.useSplitPaneEducationalTourVideoPreload)
	else nil

local FFlagSplitPaneEducationalTourSkipOnDeepLink = require(script.Parent.Parent.Flags.FFlagSplitPaneEducationalTourSkipOnDeepLink)

local deepLinkLuaReceiverStatusStore =
	if FFlagSplitPaneEducationalTourSkipOnDeepLink then require(parent.DeepLink).DeepLinkLuaReceiverStatusStore else nil

local FStringSplitPaneEducationalTourKeepOnDeepLinkPatterns = require(script.Parent.Parent.Flags.FStringSplitPaneEducationalTourKeepOnDeepLinkPatterns)

local FFlagSplitPaneEducationalTourTelemetry = require(script.Parent.Parent.Flags.FFlagSplitPaneEducationalTourTelemetry)

local SplitPaneEducationalTourTelemetry = if FFlagSplitPaneEducationalTourTelemetry
	then require(script.Parent.Parent.Telemetry.SplitPaneEducationalTourTelemetry)
	else nil

local isSplitPaneEducationalTourGuiObjectVisible = require(script.Parent.isSplitPaneEducationalTourGuiObjectVisible)
local getSplitPaneEducationalTourStore = require(script.Parent.Parent.Stores.getSplitPaneEducationalTourStore)
local SplitPaneStore = require(script.Parent.Parent.Stores.SplitPaneStore)

local Flags = Foundation.Utility.Flags
local useOverlay = Foundation.Hooks.useOverlay
local useScaledValue = Foundation.Hooks.useScaledValue
local useTokens = Foundation.Hooks.useTokens
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useFocusOnMount = FocusNavigationUtils.useFocusOnMount
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local Input = Responsive.Input
local usePreferredInput = Responsive.usePreferredInput
local useDefaultFocusBehavior = ReactFocusNavigation.useDefaultFocusBehavior

local SupportPaneMode = AppSplitView.Enums.SupportPaneMode

local totalSteps = #SplitPaneEducationalTourSteps

local clamped = math.min(FIntSplitPaneEducationalTourStartDelayMs, 3000)

local holdsInputBeforeTooltip = clamped > 0

local function selectStatusBarHeight(p)
	return if p.TopBar ~= nil then p.TopBar.statusBarHeight else 0
end

local function selectIsCentralOverlayOpen(p): boolean
	return p.CentralOverlay ~= nil and p.CentralOverlay.OverlayType ~= nil
end

local function useAnchorRef(current) -- 6 equivalent calls inferred from this helper
	return React.useMemo(function()
		return if current ~= nil then { current = current } else nil
	end, { current })
end

local function SplitPaneEducationalTourBody(props)
	local supportPaneRef = props.supportPaneRef
	local supportPaneMode = props.supportPaneMode
	local isCollapsed = supportPaneMode == SupportPaneMode.Collapsed
	local isSupportSurfaceEligible = props.isSupportSurfaceEligible

	local tourStore = props.tourStore
	local store = SplitPaneStore.getStore()
	local stepIndex = props.stepIndex
	local shouldDefaultToCollapsed = useSignalState(store.getShouldDefaultToCollapsed)
	local collapsedExpandButtonRect = useSignalState(tourStore.getCollapsedExpandButtonRect)
	local signalState = useSignalState(tourStore.getCollapsedExpandButtonInstance)
	local collapsedExpandButton = useAnchorRef(signalState) -- inferred equivalent call

	local supportOverlayTopInset = useSelector(selectStatusBarHeight)
	local bottomPaneTooltipAnchorInstance, setBottomPaneTooltipAnchorInstance = React.useState(nil)

	local gamepadCollapsedTooltipAnchorInstance, setGamepadCollapsedTooltipAnchorInstance = React.useState(nil)

	local gamepadStepTwoTooltipAnchorInstance, setGamepadStepTwoTooltipAnchorInstance = React.useState(nil)
	local gamepadFinalTooltipAnchorInstance, setGamepadFinalTooltipAnchorInstance = React.useState(nil)
	local topRightControlInstance, setTopRightControlInstance = React.useState(nil)
	local bottomPane = useAnchorRef(bottomPaneTooltipAnchorInstance) -- inferred equivalent call
	local gamepadCollapsedStepOne = useAnchorRef(gamepadCollapsedTooltipAnchorInstance) -- inferred equivalent call
	local gamepadStepTwo = useAnchorRef(gamepadStepTwoTooltipAnchorInstance) -- inferred equivalent call
	local gamepadFinal = useAnchorRef(gamepadFinalTooltipAnchorInstance) -- inferred equivalent call
	local topRightControl = useAnchorRef(topRightControlInstance) -- inferred equivalent call

	local state, setState = React.useState(nil)
	React.useLayoutEffect(function()
		setState(if supportPaneRef ~= nil then supportPaneRef.current else nil)
	end, { supportPaneRef })
	local supportPaneRect = useTrackedRect(state)

	local guiObject = useOverlay()

	local trackedRect = useTrackedRect(if guiObject and guiObject:IsA("GuiObject") then guiObject else nil)
	local min = if trackedRect ~= nil then trackedRect.Min else nil
	local tokens = useTokens()
	local localized = useLocalization({
		continueButton = "Feature.SplitPane.Tour.Button.Continue",
		finishTourButton = "Feature.SplitPane.Tour.Button.FinishTour",
		skipTourButton = "Feature.SplitPane.Tour.Button.SkipTour",
		stepOneCollapsedDescription = "Feature.SplitPane.Tour.Step1.Description.Collapsed",
		stepOneExpandedDescription = "Feature.SplitPane.Tour.Step1.Description.Expanded",
		stepOneTitle = "Feature.SplitPane.Tour.Step1.Title",
		stepTwoDescription = "Feature.SplitPane.Tour.Step2.Description",
		stepTwoTitle = "Feature.SplitPane.Tour.Step2.Title",
		stepThreeDescription = "Feature.SplitPane.Tour.Step3.Description",
		stepThreeTitle = "Feature.SplitPane.Tour.Step3.Title",
	})
	local mediaWidth = useScaledValue(
		if Flags.FoundationEducationalTooltipRefresh then 280 else 320
	)
	local focusRoot = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		shouldRestoreFocus = false,
	})
	local defaultFocusBehavior, fn = useDefaultFocusBehavior(focusRoot)
	local setFocusSurfaceRef = React.useCallback(function(current)
		if typeof(fn) == "function" then
			fn(current)
		elseif fn ~= nil then
			fn.current = current
		end
	end, { fn })
	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()
	local preferredInput = usePreferredInput()
	local isDirectional = preferredInput == Input.Directional
	local isTvRemoteDevice = if FFlagSplitPaneMicroGamepadPointerControls then useIsTvRemoteDevice() else false
	local splitPaneEducationalTourInputLayout = getSplitPaneEducationalTourInputLayout(
		isDirectional,
		isTvRemoteDevice,
		stepIndex
	)
	local ref = React.useRef(nil)
	local state2, setState2 = React.useState(nil)
	local isTooltipContentVisible, setIsTooltipContentVisible = React.useState(false)
	local focusOnMount = useFocusOnMount(defaultFocusBehavior)
	local setPrimaryActionRef = React.useCallback(function(current)
		ref.current = current
		focusOnMount(current)
	end, { focusOnMount })
	local setTooltipContentRef = React.useCallback(function(p)
		setState2(p)
		setFocusSurfaceRef(p)
	end, { setFocusSurfaceRef })
	React.useLayoutEffect(function()
		if state2 == nil then
			setIsTooltipContentVisible(false)
			return
		end
		local function updateVisibility() -- 2 equivalent calls inferred from this helper
			setIsTooltipContentVisible(isSplitPaneEducationalTourGuiObjectVisible(state2))
		end
		updateVisibility() -- inferred equivalent call
		local connections = {}
		local function observeVisibleAncestors()
			for _, connection in connections do
				connection:Disconnect()
			end
			connections = {}
			local guiObject = state2
			while guiObject ~= nil do
				if guiObject:IsA("GuiObject") then
					table.insert(connections, guiObject:GetPropertyChangedSignal("Visible"):Connect(updateVisibility))
				end
				guiObject = guiObject.Parent
			end
			updateVisibility() -- inferred equivalent call
		end
		observeVisibleAncestors()
		local ancestryChangedConnection = state2.AncestryChanged:Connect(observeVisibleAncestors)
		return function()
			ancestryChangedConnection:Disconnect()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { state2 })

	local splitPaneEducationalTourPresentation = getSplitPaneEducationalTourPresentation({
		stepIndex = stepIndex,
		isSupportPaneCollapsed = isCollapsed,
		isDirectionalInput = splitPaneEducationalTourInputLayout.isGamepadPlacement,
		collapsedExpandButtonRect = collapsedExpandButtonRect,
		supportPaneRect = supportPaneRect,
		anchors = {
			gamepadCollapsedStepOne = gamepadCollapsedStepOne,
			collapsedExpandButton = collapsedExpandButton,
			gamepadStepTwo = gamepadStepTwo,
			bottomPane = bottomPane,
			gamepadFinal = gamepadFinal,
			topRightControl = topRightControl,
			supportPane = supportPaneRef,
		},
		collapsedSpotlightPadding = 4,
	})
	local splitPaneEducationalTourLifecycle = useSplitPaneEducationalTourLifecycle({
		isSupportSurfaceEligible = isSupportSurfaceEligible,
		stepIndex = stepIndex,
		totalSteps = totalSteps,
		supportPaneMode = supportPaneMode,
		shouldDefaultToCollapsed = shouldDefaultToCollapsed,
		isSupportPaneCollapsed = isCollapsed,
		tourStore = tourStore,
		splitPaneStore = store,
	})

	local state3, setState3 = React.useState(not holdsInputBeforeTooltip)
	React.useEffect(function()
		if not holdsInputBeforeTooltip then
			return
		end
		local flag = false
		task.delay(clamped / 1000, function()
			if not flag then
				setState3(true)
			end
		end)
		return function()
			flag = true
		end
	end, {})

	React.useEffect(function()
		if isTooltipContentVisible or not state3 then
			return
		end
		local flag = false
		task.delay(5, function()
			if not flag then
				if FFlagSplitPaneEducationalTourTelemetry then
					SplitPaneEducationalTourTelemetry.logAbandoned(
						SplitPaneEducationalTourTelemetry.EndReason.TooltipHiddenTimeout,
						tourStore.getStepIndex(false),
						totalSteps,
						store.getSupportPaneMode(false) == SupportPaneMode.Collapsed
					)
				end
				splitPaneEducationalTourLifecycle.endTour()
			end
		end)
		return function()
			flag = true
		end
	end, { isTooltipContentVisible, state3, splitPaneEducationalTourLifecycle.endTour, tourStore, store })
	React.useEffect(function()
		if ref.current ~= nil and (preferredInput == Input.Directional or GuiService.SelectedCoreObject ~= nil) then
			focusGuiObject(ref.current)
		end
	end, { stepIndex, preferredInput, focusGuiObject, state3 })
	local step = SplitPaneEducationalTourSteps[stepIndex]

	local splitPaneEducationalTourTooltipModel
	if state3 then
		splitPaneEducationalTourTooltipModel = getSplitPaneEducationalTourTooltipModel({
			stepIndex = stepIndex,
			totalSteps = totalSteps,
			step = step,
			isCollapsedStepOne = splitPaneEducationalTourPresentation.isCollapsedStepOne,
			isDirectionalInput = splitPaneEducationalTourInputLayout.isGamepadPlacement,
			isGamepadVideo = splitPaneEducationalTourInputLayout.isGamepadVideo,
			localized = localized,
		})
	end

	local hasPresentedTooltip, setHasPresentedTooltip = React.useState(false)
	React.useEffect(function()
		if isTooltipContentVisible then
			setHasPresentedTooltip(true)
		end
	end, { isTooltipContentVisible })

	local ref2 = React.useRef(false)
	React.useEffect(function()
		if not ref2.current and step ~= nil and state2 ~= nil and isTooltipContentVisible then
			ref2.current = true
			tourStore.notifyTourVisible()
		end
	end, { step, state2, isTooltipContentVisible, tourStore.notifyTourVisible })

	local ref3 = React.useRef(0)
	React.useEffect(function()
		if
			FFlagSplitPaneEducationalTourTelemetry
			and ref3.current ~= stepIndex
			and isTooltipContentVisible
			and state2 ~= nil
			and isSplitPaneEducationalTourGuiObjectVisible(state2)
		then
			ref3.current = stepIndex
			SplitPaneEducationalTourTelemetry.logStepShown(stepIndex, totalSteps, isCollapsed)
		end
	end, { isTooltipContentVisible, state2, stepIndex, isCollapsed })
	local callback = React.useCallback(function()
		if FFlagSplitPaneEducationalTourTelemetry then
			SplitPaneEducationalTourTelemetry.logStepAdvanced(
				stepIndex,
				totalSteps,
				stepIndex == 1 and isCollapsed
			)
		end
		splitPaneEducationalTourLifecycle.handleNext()
	end, { splitPaneEducationalTourLifecycle.handleNext, stepIndex, isCollapsed })
	local isFinal = splitPaneEducationalTourTooltipModel ~= nil and splitPaneEducationalTourTooltipModel.isFinal
	local callback2 = React.useCallback(function()
		if FFlagSplitPaneEducationalTourTelemetry then
			SplitPaneEducationalTourTelemetry.logUserEnded(
				isFinal,
				stepIndex,
				totalSteps,
				store.getSupportPaneMode(false) == SupportPaneMode.Collapsed
			)
		end
		splitPaneEducationalTourLifecycle.endTour()
	end, { splitPaneEducationalTourLifecycle.endTour, isFinal, stepIndex, store })

	return React.createElement(SplitPaneEducationalTourView, {
		isTooltipContentVisible = isTooltipContentVisible,
		hasPresentedTooltip = hasPresentedTooltip,
		holdsInputBeforeTooltip = holdsInputBeforeTooltip,
		supportPaneRect = supportPaneRect,
		overlayOrigin = min or Vector2.zero,
		overlayInstance = guiObject,
		supportOverlayTopInset = supportOverlayTopInset,
		presentation = splitPaneEducationalTourPresentation,
		tooltipModel = splitPaneEducationalTourTooltipModel,
		tokens = tokens,
		mediaWidth = mediaWidth,
		videoAspectRatio = 1.5,
		setPrimaryActionRef = setPrimaryActionRef,
		setTooltipContentRef = setTooltipContentRef,
		setFocusSurfaceRef = setFocusSurfaceRef,
		setGamepadCollapsedTooltipAnchorInstance = setGamepadCollapsedTooltipAnchorInstance,
		setBottomPaneTooltipAnchorInstance = setBottomPaneTooltipAnchorInstance,
		setGamepadStepTwoTooltipAnchorInstance = setGamepadStepTwoTooltipAnchorInstance,
		setGamepadFinalTooltipAnchorInstance = setGamepadFinalTooltipAnchorInstance,
		setTopRightControlInstance = setTopRightControlInstance,
		onNext =
			if FFlagSplitPaneEducationalTourTelemetry then callback else splitPaneEducationalTourLifecycle.handleNext,
		onEnd = if FFlagSplitPaneEducationalTourTelemetry then callback2 else splitPaneEducationalTourLifecycle.endTour,
	})
end

local list = {}
for _, text in string.split(FStringSplitPaneEducationalTourKeepOnDeepLinkPatterns, ",") do
	local result = string.match(text, "^%s*(.-)%s*$")
	if result ~= nil and result ~= "" then
		table.insert(list, result)
	end
end
local function isKeepOnDeepLink(signalState: string): boolean
	local entry = string.split(string.lower(signalState), "?")[1]

	for _, item in list do
		local success, result = pcall(string.find, entry, item)
		if success and result ~= nil then
			return true
		end
	end
	return false
end

local function SplitPaneEducationalTour(props)
	local splitPaneEducationalTourStore = getSplitPaneEducationalTourStore(false)
	local stepIndex = useSignalState(splitPaneEducationalTourStore.getStepIndex)
	local signalState = useSignalState(splitPaneEducationalTourStore.getIsOpen)
	local signalState2 = useSignalState(splitPaneEducationalTourStore.getPendingUserId)
	local signalState3 = useSignalState(LocalUserIdStore.getCurrentUserId)
	local result = useSelector(selectIsCentralOverlayOpen)

	local isSupportSurfaceEligible = props.isSupportSurfaceEligible and not result
	if FFlagSplitPaneEducationalTourPreloadVideos then
		useSplitPaneEducationalTourVideoPreload(signalState or FFlagDebugSplitPaneEducationalTourAutoStart)
	end

	local signalState4
	if FFlagSplitPaneEducationalTourSkipOnDeepLink then
		signalState4 = useSignalState(deepLinkLuaReceiverStatusStore(false).getLastDetectedPostAuthUrl)
	end

	local flag = signalState4 ~= nil and signalState4 ~= "" and not isKeepOnDeepLink(signalState4)
	React.useEffect(function()
		if FFlagSplitPaneEducationalTourTelemetry and signalState and signalState2 == signalState3 then
			SplitPaneEducationalTourTelemetry.logDelivered(totalSteps)
		end
	end, { signalState, signalState2, signalState3 })
	local ref = React.useRef(false)
	React.useEffect(
		function()
			if signalState and signalState2 ~= signalState3 then
				if FFlagSplitPaneEducationalTourTelemetry then
					SplitPaneEducationalTourTelemetry.logAbandoned(
						if signalState3 == "" then SplitPaneEducationalTourTelemetry.EndReason.HostUnmounted else SplitPaneEducationalTourTelemetry.EndReason.UserChanged,
						stepIndex,
						totalSteps,
						SplitPaneStore.getStore().getSupportPaneMode(false) == SupportPaneMode.Collapsed
					)
				end
				splitPaneEducationalTourStore.discardPendingTour()
				return
			end

			if flag and not splitPaneEducationalTourStore.getHasShownTour(false) and (signalState or stepIndex > 0) then
				if FFlagSplitPaneEducationalTourTelemetry then
					SplitPaneEducationalTourTelemetry.logAbandoned(
						SplitPaneEducationalTourTelemetry.EndReason.DeepLink,
						stepIndex,
						totalSteps,
						SplitPaneStore.getStore().getSupportPaneMode(false) == SupportPaneMode.Collapsed
					)
				end
				splitPaneEducationalTourStore.discardPendingTour()
				return
			end
			if signalState and stepIndex == 0 then
				ref.current = false
			end
			if signalState and isSupportSurfaceEligible and not ref.current then
				ref.current = true
				splitPaneEducationalTourStore.setStepIndex(1)
			end
			if not signalState then
				ref.current = false
			end
		end,
		{
			signalState,
			signalState2,
			signalState3,
			stepIndex,
			isSupportSurfaceEligible,
			flag,
			splitPaneEducationalTourStore.getHasShownTour,
			splitPaneEducationalTourStore.setStepIndex,
			splitPaneEducationalTourStore.discardPendingTour,
		}
	)

	local ref2 = React.useRef(false)
	React.useEffect(function()
		if
			FFlagDebugSplitPaneEducationalTourAutoStart
			and isSupportSurfaceEligible
			and not flag
			and not ref2.current
		then
			ref2.current = true
			splitPaneEducationalTourStore.setStepIndex(1)
		end
	end, { isSupportSurfaceEligible, flag, splitPaneEducationalTourStore.setStepIndex })

	React.useEffect(function()
		return function()
			if FFlagSplitPaneEducationalTourTelemetry then
				local store = SplitPaneStore.getStore()

				SplitPaneEducationalTourTelemetry.logAbandoned(
					if store.getIsBreakpointEnabled(false) then SplitPaneEducationalTourTelemetry.EndReason.HostUnmounted else SplitPaneEducationalTourTelemetry.EndReason.BreakpointLost,
					splitPaneEducationalTourStore.getStepIndex(false),
					totalSteps,
					store.getSupportPaneMode(false) == SupportPaneMode.Collapsed
				)
			end
			splitPaneEducationalTourStore.discardPendingTour()
		end
	end, { splitPaneEducationalTourStore.discardPendingTour, splitPaneEducationalTourStore.getStepIndex })

	if stepIndex == 0 then
		return nil
	end

	return React.createElement(SplitPaneEducationalTourBody, {
		supportPaneRef = props.supportPaneRef,
		supportPaneMode = props.supportPaneMode,
		isSupportSurfaceEligible = isSupportSurfaceEligible,
		tourStore = splitPaneEducationalTourStore,
		stepIndex = stepIndex,
	})
end

return SplitPaneEducationalTour