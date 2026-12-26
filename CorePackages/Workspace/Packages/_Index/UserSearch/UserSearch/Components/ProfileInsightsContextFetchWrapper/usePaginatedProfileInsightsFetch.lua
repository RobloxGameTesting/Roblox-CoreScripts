local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local React = require(parent.React)
local Dash = require(parent.Dash)
local useMatchSearchPagination = require(UserSearch.Utils.useMatchSearchPagination)

local ProfileInsights = require(parent.ProfileInsights)
local SignalsReact = require(parent.SignalsReact)

local LocalTypes = require(UserSearch.Common.LocalTypes)
local GraphQLServer = require(parent.GraphQLServer)

local FFlagPlayerSearchEnableOnlineFrequents = require(parent.SharedFlags).FFlagPlayerSearchEnableOnlineFrequents
local FFlagUserSearchClassmatesInsight = require(parent.SharedFlags).FFlagUserSearchClassmatesInsight

local function fn(signalState)
	return Dash.reduce(signalState, function(byTargetUserId, value)
		byTargetUserId[value.targetUserId] = value
		return byTargetUserId
	end, {})
end

local function fn2(searchKeyword: string): string -- 1 equivalent call inferred from this helper
	return "PROFILE_INSIGHTS_SEARCH_PAGE_ID" .. ":" .. searchKeyword
end

local function usePaginatedProfileInsightsFetch(data)
	local users = data.users or {}
	local matchSearchPagination = useMatchSearchPagination({ users = users })

	local userIds = React.useMemo(function()
		return Dash.map(matchSearchPagination, function(p)
			return p.id
		end)
	end, { matchSearchPagination })

	local profileInsights = ProfileInsights.ProfileInsightsStore(false).getProfileInsightsByPage({
		pageId = fn2(data.searchKeyword), -- inferred equivalent call
		userIds = userIds,
		rankingStrategy = if FFlagPlayerSearchEnableOnlineFrequents then data.rankingStrategy else nil,
		count = if FFlagUserSearchClassmatesInsight and FFlagPlayerSearchEnableOnlineFrequents and data.rankingStrategy
			then 3
			else nil,
	})

	local signalState = SignalsReact.useSignalState(profileInsights(false).data.getProfileInsights)

	local result = React.useMemo(function()
		return fn(signalState)
	end, { signalState })

	return result
end

return usePaginatedProfileInsightsFetch