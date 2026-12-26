local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local React = require(parent.React)
local usePaginatedProfileInsightsFetch = require(script.Parent.usePaginatedProfileInsightsFetch)
local LocalTypes = require(UserSearch.Common.LocalTypes)

local function ProfileInsightsContextFetchWrapper(data)
	local paginatedProfileInsightsFetch = usePaginatedProfileInsightsFetch({
		users = data.users or {},
		searchKeyword = data.searchParameters.searchKeyword,
	}) or {}

	return data.renderComponent(paginatedProfileInsightsFetch)
end

return ProfileInsightsContextFetchWrapper