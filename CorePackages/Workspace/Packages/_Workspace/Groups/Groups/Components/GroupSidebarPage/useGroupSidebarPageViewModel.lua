local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local Navigation = require(parent.Navigation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local Display = require(parent.Display)
local FFlagEnableGroupOverviewPane = require(parent.SharedFlags).FFlagEnableGroupOverviewPane
local FFlagDataHydrationStaleTime = require(parent.SharedFlags).FFlagDataHydrationStaleTime
local FFlagEnableGroupSidebarSdui = require(parent.SharedFlags).FFlagEnableGroupSidebarSdui
local FFlagEnableGroupHeader = require(parent.SharedFlags).FFlagEnableGroupHeader
local constants = require(Groups.Common.constants)
local useGroupsWrapperContext = require(Groups.Contexts.useGroupsWrapperContext)
local useIsCompactTouch = require(Groups.Hooks.useIsCompactTouch)
local useOnChange = require(Groups.Hooks.useOnChange)
local useGroupSidebarAnalytics = require(Groups.Hooks.useGroupSidebarAnalytics)
local useGroupSidebarPageAnalytics = require(script.Parent.useGroupSidebarPageAnalytics)
local GroupSidebarContext = require(Groups.Contexts.GroupSidebarContext)
local groupSidebarActions = require(Groups.Navigation.groupSidebarActions)
local groupDestinations = require(Groups.Navigation.groupDestinations)
local getGroupTabUrl = require(Groups.Common.getGroupTabUrl)
local getGroupSduiPageConfig = require(Groups.Common.getGroupSduiPageConfig)
local getGroupSduiPageConfig2 = getGroupSduiPageConfig.getGroupSduiPageConfig
local getSidebarEntryIdentifier = require(Groups.Common.getSidebarEntryIdentifier)
local sidebarChangeCounts = require(Groups.Common.sidebarChangeCounts)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local TextKeys = require(Groups.Common.TextKeys)
local getGroupPostsUrl = require(Groups.Common.getGroupPostsUrl)
local GroupsRoutes = require(Groups.Navigation.GroupsRoutes)
local getSidebarWidth = require(script.Parent.getSidebarWidth)
local createGroupSidebarState = require(Groups.Stores.createGroupSidebarState)

local function requestFor(groupSduiPageConfig, groupSidebar, selectedGroupId: string?)
	local selectedGroupId2 = if getGroupSduiPageConfig.isValidGroupId(selectedGroupId) then selectedGroupId else nil
	local groupId
	if groupSduiPageConfig.groupId and groupSidebar.isVisiting(groupSduiPageConfig.groupId, false) then
		groupId = groupSduiPageConfig.groupId
	else
		groupId = selectedGroupId2
	end
	local inputData = SduiSharedUtilities.getSduiApiStore().getInputData(
		groupSduiPageConfig.configKey,
		getSidebarEntryIdentifier(groupSduiPageConfig.configKey, false),
		false
	)
	if inputData and groupId then
		local initially_expanded_group_id = inputData.initially_expanded_group_id
		if
			initially_expanded_group_id
			and initially_expanded_group_id ~= groupId
			and not groupSidebar.hasEntryExpansion
			and groupSidebar.expanded(false)[`group:{initially_expanded_group_id}`] == nil
		then
			groupSidebar.setExpanded(`group:{initially_expanded_group_id}`, true)
		end
	end

	if groupId == nil or groupId == groupSduiPageConfig.groupId then
		return groupSduiPageConfig
	end
	local clone = table.clone(groupSduiPageConfig)
	clone.groupId = groupId
	return clone
end

local computed = Signals.createComputed(function(p)
	return getSidebarWidth(Display.GetDisplayStore(p).getViewportSize(p).X)
end)

local signal = Signals.createSignal(0)

local GroupSidebarPageView = require(script.Parent.GroupSidebarPageView)

local function useGroupSidebarPageViewModel()
	local groupsWrapperContext = useGroupsWrapperContext()
	local navigation = Navigation.useNavigation()
	local routeName = Navigation.useRouteName()
	local groupSidebar = React.useContext(GroupSidebarContext)
	assert(groupSidebar, "Community sidebar requires its page provider")
	local localization = useLocalization({
		title = TextKeys.HeadingGroups,
		create = TextKeys.ActionCreateGroup,
	})
	local groupSidebarAnalytics = useGroupSidebarAnalytics()
	local isCompactTouch = useIsCompactTouch()
	local sidebarWidth = SignalsReact.useSignalState(computed)
	local showOverview = FFlagEnableGroupOverviewPane and not isCompactTouch
	local text = showOverview and "expanded" or "compactTouch"
	local groupSduiPageConfig = React.useMemo(function()
		return getGroupSduiPageConfig2("sidebar", groupsWrapperContext.userId, groupsWrapperContext.groupId, text)
			or getGroupSduiPageConfig2("sidebar", groupsWrapperContext.userId, nil, text)
	end, { groupsWrapperContext.userId, groupsWrapperContext.groupId, text })
	assert(groupSduiPageConfig, "Invalid initial community selection")

	local loadTimer = React.useMemo(function()
		local loadTimer = SduiSharedUtilities.SduiLoadTimer.createLoadTimer(groupSduiPageConfig.surfaceKey)
		loadTimer.start("mount")
		return loadTimer
	end, { groupSduiPageConfig })
	SduiSharedUtilities.usePageScopeRef(groupSduiPageConfig.configKey)
	local signalState = SignalsReact.useSignalState(groupSidebar.selectedGroupId)
	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			local sduiApiStore = SduiSharedUtilities.getSduiApiStore()

			sduiApiStore.getData(groupSduiPageConfig.configKey).data(p)
			return sduiApiStore.getInputData(
				groupSduiPageConfig.configKey,
				getSidebarEntryIdentifier(groupSduiPageConfig.configKey, p),
				p
			)
		end)
	end, { groupSduiPageConfig })
	local signalState2 = SignalsReact.useSignalState(computed2)
	local selected_group_id = signalState2 and signalState2.selected_group_id
	local visitingGroups = React.useMemo(function()
		local group_ids = {}
		for _, v in if signalState2 and signalState2.visiting_groups then signalState2.visiting_groups else {} do
			table.insert(group_ids, v.group_id)
		end
		return group_ids
	end, { signalState2 })

	local function isListed(visitingGroup: string?): boolean
		if visitingGroup == nil then
			return false
		end
		if table.find(visitingGroups, visitingGroup) then
			return true
		end
		for _, v in if signalState2 then signalState2.groups else {} do
			if v.group_id == visitingGroup then
				return true
			end
		end
		return false
	end
	React.useEffect(function()
		groupSidebar.setVisitingGroups(visitingGroups)
	end, { groupSidebar, visitingGroups })

	local ref = React.useRef(nil)

	React.useEffect(function()
		local inputData = SduiSharedUtilities.getSduiApiStore().getInputData(
			groupSduiPageConfig.configKey,
			getSidebarEntryIdentifier(groupSduiPageConfig.configKey, false),
			false
		)

		local selectedGroupId = groupSidebar.selectedGroupId(false)
			or (if groupsWrapperContext.expandedBranch then groupsWrapperContext.groupId else inputData and inputData.selected_group_id)
		local result = requestFor(groupSduiPageConfig, groupSidebar, selectedGroupId)
		local outdated = sidebarChangeCounts.isOutdated(groupSduiPageConfig.configKey)
		local flag = false
		local counted = sidebarChangeCounts.fetchCounted(
			result,
			loadTimer,
			outdated or not FFlagDataHydrationStaleTime,
			if FFlagDataHydrationStaleTime then constants.SIDEBAR_STALE_TIME_SEC else nil
		)
		counted:finally(function()
			flag = true

			if outdated then
				groupSidebar.refreshSections()
			end
		end)

		ref.current = if flag then nil else inputData
	end, {
		groupSduiPageConfig,
		loadTimer,
		groupSidebar,
		groupsWrapperContext.expandedBranch,
		groupsWrapperContext.groupId,
	})

	local id = if groupsWrapperContext.expandedBranch then groupsWrapperContext.groupId else selected_group_id
	React.useEffect(function()
		if signalState2 and signalState and not isListed(signalState) then
			if signalState2 ~= ref.current then
				groupSidebar.selectGroup(nil)
			end
		elseif showOverview and not signalState and isListed(id) then
			groupSidebar.selectGroup(id)
		end
	end, { signalState2, signalState, id, showOverview, groupSidebar })
	useGroupSidebarPageAnalytics(signalState2 ~= nil)

	local onClose = React.useCallback(function()
		if groupsWrapperContext.navigateTo.previousView then
			groupsWrapperContext.navigateTo.previousView()
			return
		end
		navigation.goBack()
	end, { groupsWrapperContext.navigateTo.previousView, navigation })

	local ref2 = if FFlagEnableGroupHeader then React.useRef(false) else nil

	local callback = React.useCallback(
		function(groupId: string?, source: string?, key: string?, p: string?)
			if not groupId or not isListed(groupId) then
				return
			end
			if p then
				groupSidebarAnalytics.categoryClicked(groupId, p)
				groupsWrapperContext.navigateTo.webView(getGroupPostsUrl(groupId, p))
				return
			end
			if not key then
				groupSidebarAnalytics.communityClicked(groupId)
			end
			local text = `group:{groupId}`
			if not key and groupSidebar.expanded(false)[text] ~= true then
				groupSidebar.setExpanded(text, true)
			end
			local groupDestination = if key then groupDestinations[key] else nil
			if groupDestination then
				groupSidebarAnalytics.sectionClicked(groupId, groupDestination.tabKey)

				if groupDestination.webTab or not FFlagEnableGroupSidebarSdui then
					groupsWrapperContext.navigateTo.webView(getGroupTabUrl(groupId, groupDestination.webTab))
				end
				return
			end
			if FFlagEnableGroupHeader and groupId ~= groupsWrapperContext.groupId then
				ref2.current = true
			end
			groupSidebar.selectGroup(groupId)
			if isCompactTouch and FFlagEnableGroupOverviewPane then
				navigation.navigate(GroupsRoutes.GroupOverviewPane, { groupId = groupId, source = source })
			elseif not FFlagEnableGroupOverviewPane then
				groupsWrapperContext.navigateTo.groupDetails(groupId)
			end
		end,
		{
			groupSidebar,
			isCompactTouch,
			navigation,
			groupsWrapperContext.navigateTo.groupDetails,
			groupsWrapperContext.navigateTo.webView,
			if FFlagEnableGroupHeader then groupsWrapperContext.groupId else nil,
			signalState2,
			groupSidebarAnalytics,
		}
	)

	local eventCallback = ReactUtils.useEventCallback(callback)
	React.useEffect(function()
		return groupSidebarActions.register(groupSduiPageConfig.configKey, eventCallback)
	end, { groupSduiPageConfig.configKey, eventCallback })

	local eventCallback2 = ReactUtils.useEventCallback(groupSidebarAnalytics.exploreClicked)

	local onCreate = ReactUtils.useEventCallback(function()
		groupSidebarAnalytics.createClicked()
		groupsWrapperContext.navigateTo.createGroup()
	end)
	React.useEffect(function()
		return groupSidebarActions.registerExplore(groupSduiPageConfig.configKey, eventCallback2)
	end, { groupSduiPageConfig.configKey, eventCallback2 })

	local ref3 = React.useRef(nil)
	local callback2 = React.useCallback(function()
		local result = requestFor(groupSduiPageConfig, groupSidebar, groupSidebar.selectedGroupId(false))
		local refresh, v = sidebarChangeCounts.fetchRefresh(result)
		refresh:finally(function()
			groupSidebar.refreshSections()
			if v then
				task.defer(function()
					local current = ref3.current
					if current and sidebarChangeCounts.isOutdated(groupSduiPageConfig.configKey) then
						current()
					end
				end)
			end
		end)
	end, { groupSduiPageConfig, groupSidebar })
	React.useEffect(function()
		ref3.current = callback2
		return function()
			ref3.current = nil
		end
	end, { callback2 })

	local signalState3 = SignalsReact.useSignalState(groupsWrapperContext.getReturnCount or signal)
	useOnChange(signalState3, callback2)

	local signalState4 = SignalsReact.useSignalState(sidebarChangeCounts.readMembershipChangeCount)
	useOnChange(signalState4, callback2)

	local selectedId = if isListed(signalState) then signalState else selected_group_id

	if
		FFlagEnableGroupHeader
		and selectedId == nil
		and signalState2
		and getGroupSduiPageConfig.isValidGroupId(groupsWrapperContext.groupId)
		and not groupsWrapperContext.expandedBranch
		and not signalState
	then
		selectedId = groupsWrapperContext.groupId
	end

	local groupOverviewPaneSource
	if FFlagEnableGroupHeader then
		if
			not ref2.current
			and selectedId == groupsWrapperContext.groupId
			and groupsWrapperContext.groupOverviewPaneSource
		then
			groupOverviewPaneSource = groupsWrapperContext.groupOverviewPaneSource
		else
			groupOverviewPaneSource = "communitySidebar"
		end
	end
	return {
		configKey = groupSduiPageConfig.configKey,
		pageTimer = loadTimer,
		routeName = routeName,
		showOverview = showOverview,
		isCompactTouch = isCompactTouch,
		sidebarWidth = sidebarWidth,
		selectedId = selectedId,
		enterFrom = groupOverviewPaneSource,
		refresh = callback2,
		onClose = onClose,
		title = localization.title,
		createLabel = localization.create,

		canCreate = not signalState2 or signalState2.can_create_group == nil or signalState2.can_create_group,
		onCreate = onCreate,
	}
end

return useGroupSidebarPageViewModel