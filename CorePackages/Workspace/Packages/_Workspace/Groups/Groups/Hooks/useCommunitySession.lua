local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)
local HttpService = game:GetService("HttpService")
local Signals = require(parent.Signals)

local createCommunitySessionTracker = require(Groups.Analytics.createCommunitySessionTracker)
local createInputActivityTracker = require(Groups.Analytics.createInputActivityTracker)
local getAppAttentionStore = require(Groups.Analytics.getAppAttentionStore)
local getCommunityEnterFrom = require(Groups.Analytics.getCommunityEnterFrom)
local isValidGroupId = require(Groups.Common.getGroupSduiPageConfig).isValidGroupId
local useGroupsWrapperContext = require(Groups.Contexts.useGroupsWrapperContext)
local useGroupsAnalytics = require(script.Parent.useGroupsAnalytics)

local function createGetIsActive(getIsAway, getIsFocused) -- 1 equivalent call inferred from this helper
	return function(p)
		local isAway = getIsAway(p)
		local v = not getIsFocused or getIsFocused(p)
		return not isAway and v
	end
end

local function useCommunitySession(data)
	local groupsAnalytics = useGroupsAnalytics()
	local fireAnalyticsEvent = groupsAnalytics.fireAnalyticsEvent
	local getIsFocused = useGroupsWrapperContext().getIsFocused
	local groupId = data.groupId
	local source = data.source
	local locationTab = data.locationTab
	local validGroupId = isValidGroupId(groupId)

	local guid = React.useMemo(function()
		return if validGroupId then HttpService:GenerateGUID(false) else nil
	end, { fireAnalyticsEvent, getIsFocused, groupId, source, locationTab, validGroupId })

	local state, setState = React.useState(nil)

	React.useEffect(function()
		if not guid then
			return nil
		end
		local after = guid
		local flag = false
		local inputActivityTracker = createInputActivityTracker({
			clock = function()
				return DateTime.now().UnixTimestampMillis
			end,
		})
		local fn = createCommunitySessionTracker({
			fireEvent = fireAnalyticsEvent,
			getIsActive = createGetIsActive(getAppAttentionStore().getIsAway, getIsFocused), -- inferred equivalent call
			inputActivity = inputActivityTracker,
			newId = function()
				if not flag then
					flag = true
					return after
				end
				return HttpService:GenerateGUID(false)
			end,
			onSessionChange = function(sessionId)
				if sessionId ~= after then
					setState({ after = after, sessionId = sessionId })
				end
			end,
		}).start({
			groupId = tonumber(groupId),
			pageRoute = `/{locationTab}`,
			locationTab = locationTab,
			enterFrom = getCommunityEnterFrom(source),
		})
		return function()
			fn()
			inputActivityTracker.dispose()
		end
	end, { fireAnalyticsEvent, getIsFocused, groupId, source, locationTab, guid })

	if state and state.after == guid then
		return state.sessionId
	end
	return guid
end

return useCommunitySession