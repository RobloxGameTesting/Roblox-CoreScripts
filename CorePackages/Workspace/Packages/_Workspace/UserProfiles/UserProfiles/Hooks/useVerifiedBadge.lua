local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent
local SignalsReact = require(parent.SignalsReact)
local VerifiedBadgeDisplayStore = require(UserProfiles.Stores.VerifiedBadgeDisplayStore)
local verifiedBadgeDisplayStore = VerifiedBadgeDisplayStore.get()

local function useVerifiedBadge(player)
	local badgeVisibilitySignal = verifiedBadgeDisplayStore.getBadgeVisibilitySignal(player.UserId)
	local signalState = SignalsReact.useSignalState(badgeVisibilitySignal)
	return signalState
end

return useVerifiedBadge