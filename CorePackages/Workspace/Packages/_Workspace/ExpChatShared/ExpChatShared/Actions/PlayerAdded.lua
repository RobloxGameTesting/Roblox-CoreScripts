local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(
	script.Name,
	function(userId, username: string, displayName: string, hasVerifiedBadge: boolean?)
		return {
			userId = tostring(userId),
			username = username,
			displayName = displayName,
			hasVerifiedBadge = hasVerifiedBadge,
		}
	end
)