local parent = script.Parent.Parent
local ACCOUNT_SETTINGS_URL = require(parent.ACCOUNT_SETTINGS_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetBlockedUsers" }, function(callback, p)
		return callback(ACCOUNT_SETTINGS_URL, {
			currentUserId = p and p.currentUserId or nil,
		}):path("v1")
			:path("users")
			:path("get-detailed-blocked-users")
	end)
end