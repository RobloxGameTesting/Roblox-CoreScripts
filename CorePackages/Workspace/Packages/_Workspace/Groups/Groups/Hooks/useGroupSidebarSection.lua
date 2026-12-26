local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local DataHydration = require(parent.DataHydration)
local useGroupsWrapperContext = require(Groups.Contexts.useGroupsWrapperContext)
local GroupSidebarContext = require(Groups.Contexts.GroupSidebarContext)
local useOnChange = require(Groups.Hooks.useOnChange)
local constants = require(Groups.Common.constants)
local getGroupSduiPageConfig = require(Groups.Common.getGroupSduiPageConfig).getGroupSduiPageConfig
local fetchGroupSduiPage = require(Groups.Common.fetchGroupSduiPage)
local groupSidebarActions = require(Groups.Navigation.groupSidebarActions)

local function isFresh(dataUpdatedTimestamp: number?): boolean -- 1 equivalent call inferred from this helper
	return dataUpdatedTimestamp ~= nil and os.clock() - dataUpdatedTimestamp < constants.SIDEBAR_STALE_TIME_SEC
end

local function noRefreshes(): number
	return 0
end

local function useGroupSidebarSection(p, groupId: string)
	local groupsWrapperContext = useGroupsWrapperContext()
	local groupSidebar = React.useContext(GroupSidebarContext)
	local configKey = p.configKey
	local groupSduiPageConfig = React.useMemo(function()
		return getGroupSduiPageConfig("sidebarSection", groupsWrapperContext.userId, groupId)
	end, { groupsWrapperContext.userId, groupId })
	local configKey2 = if groupSduiPageConfig then groupSduiPageConfig.configKey else ""

	local callback = React.useCallback(function(p)
		if not configKey then
			return nil
		end
		local sduiApiStore = SduiSharedUtilities.getSduiApiStore()

		sduiApiStore.getData(configKey).data(p)
		local inputData = sduiApiStore.getInputData(configKey, "groupSidebarSection", p)
		if not inputData or inputData.group_id ~= groupId then
			return nil
		end
		return sduiApiStore.getRootConfig(configKey, p, `{configKey}_groupSidebarSection`)
	end, { configKey, groupId })
	local signalState = SignalsReact.useSignalState(callback)
	local callback2 = React.useCallback(function(p)
		return SduiSharedUtilities.getSduiApiStore().getRootConfig(configKey2, p, nil)
	end, { configKey2 })
	local signalState2 = SignalsReact.useSignalState(callback2)

	local callback3 = React.useCallback(function(p)
		if not configKey or callback(p) == nil then
			return nil
		end
		return SduiSharedUtilities.getSduiApiStore().getDataUpdatedTimestamp(
			configKey,
			p,
			`{configKey}_groupSidebarSection`
		)
	end, { configKey, callback })
	local callback4 = React.useCallback(function(p): boolean
		local result = callback3(p)
		local dataUpdatedTimestamp = SduiSharedUtilities.getSduiApiStore().getDataUpdatedTimestamp(configKey2, p, nil)
		return result ~= nil and (dataUpdatedTimestamp == nil or result > dataUpdatedTimestamp)
	end, { callback3, configKey2 })
	local signalState3 = SignalsReact.useSignalState(callback4)

	local ref = React.useRef(0)
	local callback5 = React.useCallback(function(p)
		return SduiSharedUtilities.getSduiApiStore().getData(configKey2).status(p)
	end, { configKey2 })
	local status = SignalsReact.useSignalState(callback5)

	local callback6 = React.useCallback(function(flag: boolean)
		if groupSduiPageConfig then
			local loadTimer = SduiSharedUtilities.SduiLoadTimer.createLoadTimer(groupSduiPageConfig.surfaceKey)
			loadTimer.start(flag and "refresh" or "mount")
			local countForLoad = if groupSidebar then groupSidebar.countForLoad(groupSduiPageConfig.configKey) else nil
			local groupSduiPage = fetchGroupSduiPage(
				groupSduiPageConfig,
				loadTimer,
				flag,
				constants.SIDEBAR_STALE_TIME_SEC
			)
			if flag then
				groupSduiPage:finally(loadTimer.logRefreshComplete)
			else
				groupSduiPage:andThen(loadTimer.logComponentReady, function() end)
			end
			if groupSidebar then
				groupSduiPage:andThen(function()
					groupSidebar.markLoaded(groupSduiPageConfig.configKey, countForLoad)
				end, function() end)
			end
		end
	end, { groupSduiPageConfig, groupSidebar })
	React.useEffect(function()
		if not groupSduiPageConfig then
			return
		end
		ref.current = os.clock()

		local missedRefresh = groupSidebar ~= nil and groupSidebar.missedRefresh(groupSduiPageConfig.configKey)
		local sduiApiStore = SduiSharedUtilities.getSduiApiStore()

		local dataUpdatedTimestamp
		if configKey then
			dataUpdatedTimestamp = sduiApiStore.getDataUpdatedTimestamp(
				configKey,
				false,
				`{configKey}_groupSidebarSection`
			)
		end

		if not missedRefresh and callback(false) ~= nil and isFresh(dataUpdatedTimestamp) then -- inferred equivalent call
			if groupSidebar then
				groupSidebar.markLoaded(groupSduiPageConfig.configKey, groupSidebar.sectionRefreshCount(false))
			end
			return
		end
		callback6(missedRefresh)
	end, { groupSduiPageConfig, callback6, callback, configKey, groupSidebar })

	React.useEffect(function()
		if groupSduiPageConfig and configKey then
			return groupSidebarActions.link(groupSduiPageConfig.configKey, configKey)
		end
		return function() end
	end, { groupSduiPageConfig, configKey })

	local signalState4 = SignalsReact.useSignalState(if groupSidebar then groupSidebar.sectionRefreshCount else noRefreshes)
	useOnChange(signalState4, function()
		local result = callback3(false)
		local flag = result ~= nil and result > ref.current
		ref.current = os.clock()
		if not flag then
			callback6(true)
		elseif groupSidebar and groupSduiPageConfig then
			groupSidebar.markLoaded(groupSduiPageConfig.configKey, signalState4)
		end
	end)
	local retry = React.useCallback(function()
		callback6(true)
	end, { callback6 })

	local root = if signalState3 and signalState then signalState else signalState2 or signalState
	local ref2 = React.useRef(nil)
	if root then
		ref2.current = { groupId = groupId, root = root }
	elseif
		status ~= DataHydration.DataHydrationTypes.DataStatus.Ready
		and ref2.current
		and ref2.current.groupId == groupId
	then
		root = ref2.current.root
	end
	return {
		root = root,
		status = status,
		retry = retry,
	}
end

return useGroupSidebarSection