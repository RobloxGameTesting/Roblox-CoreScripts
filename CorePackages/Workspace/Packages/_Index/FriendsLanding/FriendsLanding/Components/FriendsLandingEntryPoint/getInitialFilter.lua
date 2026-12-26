local FriendsLanding = script:FindFirstAncestor("FriendsLanding")

local filterStates = require(FriendsLanding.Friends.filterStates)

local dict = {
	all = filterStates.All,
	online = filterStates.Online,
	trusted = filterStates.Trusted,
}

local function getInitialFilter(text: string?)
	if text == nil then
		return filterStates.All
	end
	return dict[string.lower(text)] or filterStates.All
end

return getInitialFilter