local AppChat = script:FindFirstAncestor("AppChat")

local populateListFromIds = require(AppChat.SocialLibraries).populate.populateListFromIds
local getDeepValue = require(AppChat.Utils.getDeepValue)

return function(p, p2)
	local deepValue = getDeepValue(p, "Users") or {}

	return populateListFromIds(p2, deepValue)
end