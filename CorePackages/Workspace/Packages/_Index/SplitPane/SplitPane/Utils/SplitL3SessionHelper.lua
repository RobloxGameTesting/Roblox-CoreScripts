local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local AppSplitView = require(parent.AppSplitView)
local NavigationRodux = require(parent.NavigationRodux)
local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local SessionType = RobloxAppSessionization.SessionType
local Signals = require(parent.Signals)
local SplitPaneSessionType = require(SplitPane.SessionType)
local SplitL3Store = require(SplitPane.Stores.SplitL3Store)
local SplitPaneStore = require(SplitPane.Stores.SplitPaneStore)
local AppPage = require(parent.RobloxAppEnums).AppPage
local SplitPaneSlot = AppSplitView.Enums.SplitPaneSlot
local TempRnSwitchNavigatorName = NavigationRodux.Constants.TempRnSwitchNavigatorName

local function routeHasSupportAboveContent(list, eligibilityMap): boolean
	if eligibilityMap == nil then
		return false
	end
	local flag = false
	for i = #list, 1, -1 do
		local eligibility = eligibilityMap[list[i].name]
		if eligibility == SplitPaneSlot.Support then
			flag = true
		elseif flag and eligibility == SplitPaneSlot.Content then
			return true
		end
	end
	return false
end

local function createResolveEligibility(p) -- 1 equivalent call inferred from this helper
	if p == nil then
		return nil
	end
	return function(routeName: string)
		local v = { state = { routeName = routeName } }
		local success, result = pcall(function()
			return p.getScreenOptions(v, {})
		end)
		if success and result ~= nil and result.splitPaneEligibility ~= nil then
			return result.splitPaneEligibility
		end
		local childRouter = if p.childRouters then p.childRouters[TempRnSwitchNavigatorName] else nil

		if childRouter ~= nil then
			local success2, result2 = pcall(function()
				return childRouter.getScreenOptions(v, {})
			end)
			if success2 and result2 ~= nil and result2.splitPaneEligibility ~= nil then
				return result2.splitPaneEligibility
			end
		end
		return nil
	end
end

local currentNameSet

local function getLevel2RouteAndExclusions(items, eligibilityMap)
	if not routeHasSupportAboveContent(items, eligibilityMap) then
		currentNameSet = nil
		return items, nil
	end
	local result = {}
	local nameSet = {}
	local flag = false
	local flag2 = currentNameSet == nil
	local currentNameSet2 = currentNameSet or {}
	for _, item in items do
		local eligibility = eligibilityMap[item.name]
		if eligibility == SplitPaneSlot.Support then
			flag = true
			nameSet[item.name] = true
			if not flag2 and currentNameSet2[item.name] == nil then
				flag2 = true
			end
		elseif eligibility == SplitPaneSlot.Content or not flag then
			table.insert(result, item)
		else
			nameSet[item.name] = true
			if not flag2 and currentNameSet2[item.name] == nil then
				flag2 = true
			end
		end
	end
	if not flag2 then
		for k in currentNameSet2 do
			if nameSet[k] == nil then
				flag2 = true
				break
			end
		end
	end
	if flag2 then
		currentNameSet = nameSet
	end
	return result, currentNameSet
end

local function isAppPageName(name: string?): boolean -- 1 equivalent call inferred from this helper
	if name == nil then
		return false
	end
	return AppPage[name] ~= nil
end

local function resolveL3Page(list, eligibilityMap)
	local foundItem
	for i = #list, 1, -1 do
		local item = list[i]
		local eligibility = eligibilityMap[item.name]
		if eligibility == SplitPaneSlot.Content then
			continue
		end
		if eligibility == SplitPaneSlot.Support then
			if foundItem ~= nil then
				return foundItem, item
			end
			return item, item
		end
		if foundItem == nil and not isAppPageName(item.name) then -- inferred equivalent call
			foundItem = item
		end
	end
	return nil, nil
end

local function getSplitSubPaneTagFromRoute(list, eligibilityMap) -- 1 equivalent call inferred from this helper
	local l3Page = resolveL3Page(list, eligibilityMap)
	if l3Page == nil then
		return nil
	end
	return SplitPaneSessionType.Tag.SplitSubPane[l3Page.name] or l3Page.name
end

local function getSplitSubPaneDetailFromRoute(list, eligibilityMap) -- 1 equivalent call inferred from this helper
	local l3Page, item = resolveL3Page(list, eligibilityMap)
	if l3Page == nil then
		return nil
	end
	if l3Page.detail ~= nil then
		return l3Page.detail
	end
	if item ~= nil then
		return item.detail
	end
	return nil
end

local function getIsSplitL3Enabled(p) -- 4 equivalent calls inferred from this helper
	return SplitPaneStore.getStore().getIsBreakpointEnabled(p)
end

local function resolveEligibilityMap(list, callback)
	local eligibilityMap = {}
	for i = #list, 1, -1 do
		local item = list[i]
		if callback ~= nil then
			local result = callback(item.name)
			if result ~= nil then
				eligibilityMap[item.name] = result
			end
		end
	end
	return eligibilityMap
end

local function createGetL2Exclusions(p)
	local resolveEligibility = createResolveEligibility(p) -- inferred equivalent call
	return function(p, p2)
		if not getIsSplitL3Enabled(p) or p2 == nil then -- inferred equivalent call
			return nil
		end
		local eligibilityMap = resolveEligibilityMap(p2, resolveEligibility)
		local _, currentNameSet = getLevel2RouteAndExclusions(p2, eligibilityMap)
		return currentNameSet
	end
end

local function subscribeToRouteSignal(callback, callback2)
	local list
	local store = SplitL3Store.getStore()
	local function handleRouteChange(list, isSplitL3Enabled: boolean)
		if not isSplitL3Enabled or callback2 == nil then
			store.setPendingSplitSubPaneTag(nil)
			store.setPendingSplitSubPaneDetail(nil)
			return
		end
		local eligibilityMap = resolveEligibilityMap(list, callback2)
		local routeHasSupportAboveContent2 = routeHasSupportAboveContent(list, eligibilityMap)
		store.setPendingSplitSubPaneTag(if routeHasSupportAboveContent2 then getSplitSubPaneTagFromRoute(list, eligibilityMap) else nil) -- inferred equivalent call
		store.setPendingSplitSubPaneDetail(if routeHasSupportAboveContent2 then getSplitSubPaneDetailFromRoute(list, eligibilityMap) else nil) -- inferred equivalent call
	end
	local result = callback(function(list2)
		list = list2
		handleRouteChange(list2, getIsSplitL3Enabled(false))
	end)
	local effect = Signals.createEffect(function(p)
		local isSplitL3Enabled = getIsSplitL3Enabled(p) -- inferred equivalent call
		if list ~= nil then
			handleRouteChange(list, isSplitL3Enabled)
		end
	end)
	return function()
		if result ~= nil and result.disconnect ~= nil then
			result:disconnect()
		end
		effect()
	end
end

local function onSessionsUpdated()
	if not getIsSplitL3Enabled(false) then -- inferred equivalent call
		return
	end
	local store = SplitL3Store.getStore()
	store.setSplitL2SessionVersion(store.getSplitL2SessionVersion(false) + 1)
end

local function applySplitSubPaneSession(object, p: string?, ...)
	local flag = select("#", ...) > 0
	local splitL3AppliedDetail = if flag then ... else nil

	if not getIsSplitL3Enabled(false) then -- inferred equivalent call
		p = nil
		flag = true
		splitL3AppliedDetail = nil
	end
	local store = SplitL3Store.getStore()
	local splitL3AppliedDetail2 = store.getSplitL3AppliedDetail(false)
	local level2b = SessionType.StructuralIdentifier.Level2b
	local splitSubPane = SplitPaneSessionType.StructuralIdentifier.SplitSubPane
	local sessionExists = object:SessionExists(splitSubPane)
	local sessionTag = if sessionExists then object:GetSessionTag(splitSubPane) else nil

	local function writeAppliedDetail() -- 2 equivalent calls inferred from this helper
		if flag then
			store.setSplitL3AppliedDetail(splitL3AppliedDetail)
		else
			store.setSplitL3AppliedDetail(nil)
		end
	end

	if p == nil then
		if sessionExists then
			object:RemoveSession(splitSubPane)
		end
		store.setSplitL3AppliedDetail(nil)
		return
	end
	if not object:SessionExists(level2b) then
		return
	end
	local v = flag and splitL3AppliedDetail2 ~= splitL3AppliedDetail
	if not object:SessionExists(splitSubPane) then
		object:SetSession(level2b, splitSubPane, p)
		writeAppliedDetail() -- inferred equivalent call
	elseif sessionTag ~= p or v then
		object:ReplaceSession(splitSubPane, p)
		writeAppliedDetail() -- inferred equivalent call
	end
end

return {
	createGetL2Exclusions = createGetL2Exclusions,
	createResolveEligibility = createResolveEligibility,
	subscribeToRouteSignal = subscribeToRouteSignal,
	onSessionsUpdated = onSessionsUpdated,
	applySplitSubPaneSession = applySplitSubPaneSession,
}