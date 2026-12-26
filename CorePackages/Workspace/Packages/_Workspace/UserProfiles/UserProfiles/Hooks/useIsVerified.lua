local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local FFlagEnableVerifiedBadgeStore = require(parent.SharedFlags).FFlagEnableVerifiedBadgeStore

local UserProfileStore = require(UserProfiles.Stores.UserProfileStore)

local createComputed = Signals.createComputed

local function createIsVerifiedGetter(kind: string?)
	if not FFlagEnableVerifiedBadgeStore or kind == nil or kind == "" then
		return createComputed(function()
			return false
		end)
	end

	local namesByUserIds = UserProfileStore.get().fetchNamesByUserIds({ kind })

	return createComputed(function(p)
		local success, result = pcall(namesByUserIds, p)
		if success and result.status == "success" and #result.data > 0 then
			local entry = result.data[1]
			if entry.getIsVerified ~= nil then
				return entry.getIsVerified(p)
			end
		end
		return false
	end)
end

local function useIsVerified(p: string?)
	local isVerifiedGetter = React.useMemo(function()
		return createIsVerifiedGetter(p)
	end, { p })

	return useSignalState(isVerifiedGetter)
end

return useIsVerified