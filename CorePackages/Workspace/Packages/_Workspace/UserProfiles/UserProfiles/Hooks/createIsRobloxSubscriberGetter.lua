local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent

local Signals = require(parent.Signals)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck

local UserProfileStore = require(UserProfiles.Stores.UserProfileStore)

local createComputed = Signals.createComputed

local function createIsRobloxSubscriberGetter(kind: string?)
	if not FFlagEnableBlackbirdCheck or kind == nil or kind == "" then
		return createComputed(function()
			return false
		end)
	end

	local userProfileStore = UserProfileStore.get()
	local namesByUserIds = userProfileStore.fetchNamesByUserIds({ kind })

	return createComputed(function(p)
		local success, result = pcall(namesByUserIds, p)
		if success and result.status == "success" and #result.data > 0 then
			local entry = result.data[1]
			if entry.getHasRobloxSubscription ~= nil then
				return entry.getHasRobloxSubscription(p)
			end
		end
		return false
	end)
end

return createIsRobloxSubscriberGetter