local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local useSignalState = require(parent.SignalsReact).useSignalState

local GetExperienceInviteRetryAfterStore = require(SquadsCore.Stores.GetExperienceInviteRetryAfterStore)

local function useIsExperienceInviteRetryBlocked(p: string?): boolean
	local experienceInviteRetryAfterStore = GetExperienceInviteRetryAfterStore(false)
	local signalState = useSignalState(experienceInviteRetryAfterStore.getBlockedSquadId)
	return p ~= nil and signalState == p
end

return useIsExperienceInviteRetryBlocked