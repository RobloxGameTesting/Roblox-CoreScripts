local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local DataHydration = require(parent.DataHydration)
local Display = require(parent.Display)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)
local Promise = require(parent.Promise)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local FFlagDataHydrationStaleTime = require(parent.SharedFlags).FFlagDataHydrationStaleTime
local FFlagGroupCommunitySessionTelemetry = require(parent.SharedFlags).FFlagGroupCommunitySessionTelemetry
local FFlagEnableGroupHeader = require(parent.SharedFlags).FFlagEnableGroupHeader
local FFlagSduiGroupTelemetryHandlers = require(parent.SharedFlags).FFlagSduiGroupTelemetryHandlers

local constants = require(Groups.Common.constants)
local sidebarChangeCounts = require(Groups.Common.sidebarChangeCounts)
local getGroupSduiPageConfig = require(Groups.Common.getGroupSduiPageConfig)
local refreshSduiPage = require(Groups.Common.refreshSduiPage)
local fetchSduiPageOnMount = require(Groups.Common.fetchSduiPageOnMount)
local getHeaderEntryIdentifier = require(Groups.Common.getHeaderEntryIdentifier)
local Types = require(Groups.Common.Types)
local useGroupsWrapperContext = require(Groups.Contexts.useGroupsWrapperContext)
local GroupPageFrameView = require(script.Parent.GroupPageFrameView)

local useCommunitySession =
	if FFlagGroupCommunitySessionTelemetry then require(Groups.Hooks.useCommunitySession) else nil

local computed = Signals.createComputed(function(p)
	return Display.GetDisplayStore(p).getDeviceSafePadding(p).top
end)

local function useGroupPageFrameViewModel(data)
	local groupsWrapperContext = useGroupsWrapperContext()
	local groupSduiPageConfig = React.useMemo(function()
		return getGroupSduiPageConfig.getGroupSduiPageConfig("header", groupsWrapperContext.userId, data.groupId)
	end, { groupsWrapperContext.userId, data.groupId })

	local loadTimer = React.useMemo(function()
		if not groupSduiPageConfig then
			return nil
		end
		local loadTimer = SduiSharedUtilities.SduiLoadTimer.createLoadTimer(groupSduiPageConfig.surfaceKey)
		loadTimer.start("mount")
		return loadTimer
	end, { groupSduiPageConfig })

	React.useEffect(function()
		if not groupSduiPageConfig or not loadTimer then
			return
		end
		if FFlagDataHydrationStaleTime then
			fetchSduiPageOnMount(groupSduiPageConfig, loadTimer, constants.HEADER_STALE_TIME_SEC)
		else
			refreshSduiPage(groupSduiPageConfig, false, loadTimer)
		end
	end, { groupSduiPageConfig, loadTimer })

	local refreshHeader = React.useCallback(function()
		if not groupSduiPageConfig then
			return Promise.resolve()
		end
		return refreshSduiPage(groupSduiPageConfig, true)
	end, { groupSduiPageConfig })

	React.useEffect(function()
		if not groupSduiPageConfig then
			return nil
		end
		return sidebarChangeCounts.answerMembershipChanges(groupSduiPageConfig.configKey, refreshHeader)
	end, { groupSduiPageConfig, refreshHeader })

	local waitForMembershipRefresh = React.useCallback(function(p: number)
		if not groupSduiPageConfig then
			return Promise.resolve()
		end
		return sidebarChangeCounts.waitForMembershipRefresh(groupSduiPageConfig.configKey, p, refreshHeader)
	end, { groupSduiPageConfig, refreshHeader })

	local getReturnCount = groupsWrapperContext.getReturnCount
	React.useEffect(function()
		if not getReturnCount then
			return nil
		end
		local lastReturnCount = getReturnCount(false)
		return Signals.createEffect(function(p)
			local returnCount = getReturnCount(p)
			if returnCount ~= lastReturnCount then
				lastReturnCount = returnCount
				refreshHeader()
			end
		end)
	end, { getReturnCount, refreshHeader })

	local retryFailedHeader = React.useCallback(function()
		if
			groupSduiPageConfig
			and SduiSharedUtilities.getSduiApiStore().getData(groupSduiPageConfig.configKey).status(false) == DataHydration.DataStatus.Failed
		then
			refreshHeader()
		end
	end, { groupSduiPageConfig, refreshHeader })

	local communitySession
	if FFlagGroupCommunitySessionTelemetry then
		communitySession = useCommunitySession({
			groupId = if data.locationTab == constants.OVERVIEW_LOCATION_TAB then data.groupId else nil,
			source = data.enterFrom,
			locationTab = data.locationTab,
		})
	end

	local tokens = Foundation.Hooks.useTokens()
	local includeNavigationHeaderBar = data.includeNavigationHeaderBar == true
	local statusBarHeight = SignalsReact.useSignalState(computed)
	local topOverlayHeight = if includeNavigationHeaderBar then statusBarHeight + tokens.Size.Size_1400 else 0
	local preferredInput = Responsive.usePreferredInput()

	local sessionId
	if FFlagSduiGroupTelemetryHandlers then
		local guid = React.useMemo(function()
			return game:GetService("HttpService"):GenerateGUID(false)
		end, { data.groupId })
		sessionId = communitySession or guid
	end

	local ref = React.useRef(nil)
	local frameContext = React.useMemo(
		function()
			return {
				scrollingFrameRef = ref,
				retryFailedHeader = retryFailedHeader,
				onCloseActivated = data.onCloseActivated,
				enterFrom = data.enterFrom,
				locationTab = data.locationTab,
				sessionId = sessionId,
				refreshHeader = refreshHeader,
				waitForMembershipRefresh = waitForMembershipRefresh,
				topOverlayHeight = topOverlayHeight,
			}
		end,
		{
			topOverlayHeight,
			data.enterFrom,
			data.locationTab,
			sessionId,
			data.onCloseActivated,
			retryFailedHeader,
			refreshHeader,
			waitForMembershipRefresh,
		}
	)

	local configKey = if groupSduiPageConfig then groupSduiPageConfig.configKey else nil

	local v = if FFlagEnableGroupHeader
		then React.useMemo(function()
			return Signals.createComputed(function(p)
				return if configKey then getHeaderEntryIdentifier(configKey, p) else nil
			end)
		end, { configKey })
		else nil

	local headerIdentifier = if v then SignalsReact.useSignalState(v) else nil
	local pageEntrySnackbar = SduiSharedUtilities.usePageEntrySnackbar(configKey or "")

	React.useEffect(function()
		if configKey then
			SduiSharedUtilities.getSduiPageEntrySnackbarStore().hide(configKey)
		end
	end, { configKey })
	local earlyIsFocused = Navigation.useEarlyIsFocused()
	local lastInputMode = FocusNavigationUtils.useLastInputMode()

	return {
		frameContext = frameContext,
		view = {
			headerConfigKey = configKey,
			headerIdentifier = headerIdentifier,
			headerLoadTimer = loadTimer,
			includeNavigationHeaderBar = includeNavigationHeaderBar,
			screenTopOffset =
				if includeNavigationHeaderBar and Display.shouldUseDeviceSafeInsets then statusBarHeight else 0,
			statusBarHeight = statusBarHeight,
			topOverlayHeight = topOverlayHeight,
			showsBackButton = includeNavigationHeaderBar and preferredInput ~= Responsive.Input.Directional,
			onCloseActivated = data.onCloseActivated,
			scrollingFrameRef = ref,
			scrollingEnabled = lastInputMode == "Cursor",
			snackbar = if earlyIsFocused then pageEntrySnackbar.snackbarConfig else nil,
			onSnackbarDismissed = pageEntrySnackbar.onDismiss,
			children = data.children,
		},
	}
end

return useGroupPageFrameViewModel