local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local useCurrentSquadMember = require(script.Parent.useCurrentSquadMember)

local React = require(parent.React)
local RoduxSquads = require(parent.RoduxSquads)

local GetFFlagEnablePartyVoiceOnlyForEligibleUsers = require(SquadsCore.Flags.GetFFlagEnablePartyVoiceOnlyForEligibleUsers)
local GetFStringPartyVoiceEligibilityAllowList = require(SquadsCore.Flags.GetFStringPartyVoiceEligibilityAllowList)

function getIsUserWhitelisted(p: number): boolean
	for match in GetFStringPartyVoiceEligibilityAllowList():gmatch("%d+") do
		if tonumber(match) == p then
			return true
		end
	end
	return false
end

function useIsUserPartyVoiceEligible(p: number)
	local currentSquadMember = useCurrentSquadMember(p)

	local partyVoiceEligible = React.useMemo(function()
		return currentSquadMember and currentSquadMember.partyVoiceEligible == true
	end, { currentSquadMember })

	local isUserWhitelisted = React.useMemo(function()
		return getIsUserWhitelisted(p)
	end, { p })

	return partyVoiceEligible or isUserWhitelisted
end

if not GetFFlagEnablePartyVoiceOnlyForEligibleUsers() then
	return function(_: number): boolean
		return true
	end
end

return useIsUserPartyVoiceEligible