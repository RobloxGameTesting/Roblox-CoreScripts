local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local DataHydration = require(parent.DataHydration)

local function notifyCommunityMembershipChanged()
	DataHydration.Group.getGroupInfoStore(false).notifyMembershipChanged()
end

return notifyCommunityMembershipChanged