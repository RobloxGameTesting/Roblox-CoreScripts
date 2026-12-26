local FriendsLanding = script:FindFirstAncestor("FriendsLanding")

local filterStates = require(FriendsLanding.Friends.filterStates)
local pageSections = require(FriendsLanding.Friends.pageSections)

local dict = {
	candidates = { section = pageSections.TrustedFriendCandidates, filter = filterStates.Trusted },
}

local function getInitialSection(text: string?, filter: string)
	if text == nil then
		return nil
	end
	local entry = dict[string.lower(text)]

	if entry == nil or entry.filter ~= filter then
		return nil
	end
	return entry.section
end

return getInitialSection