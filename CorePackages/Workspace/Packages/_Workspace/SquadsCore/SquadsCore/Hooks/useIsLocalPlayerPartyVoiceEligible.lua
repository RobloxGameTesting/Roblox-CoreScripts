local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local useIsUserPartyVoiceEligible = require(script.Parent.useIsUserPartyVoiceEligible)

function useIsLocalPlayerPartyVoiceEligible()
	local result = useSelector(function(p): number
		if p and p.LocalUserId then
			return tonumber(p.LocalUserId) or 0
		end
		return 0
	end)

	local flag = false
	if result == 0 then
		flag = true
	end
	local isUserPartyVoiceEligible = useIsUserPartyVoiceEligible(result)
	return isUserPartyVoiceEligible, flag
end

return useIsLocalPlayerPartyVoiceEligible