local Players = game:GetService("Players")

local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local dependencies = require(Squads.dependencies)

local React = dependencies.React
local useCurrentSquadSelector = dependencies.Hooks.useCurrentSquadSelector

local GetFFlagEnablePartyVoiceOnlyForEligibleUsers = require(parent.SquadsCore.Flags).GetFFlagEnablePartyVoiceOnlyForEligibleUsers

local GetFStringPartyVoiceEligibilityAllowList = require(parent.SquadsCore.Flags).GetFStringPartyVoiceEligibilityAllowList

function getIsUserWhitelisted(userId: number): boolean
	for match in GetFStringPartyVoiceEligibilityAllowList():gmatch("%d+") do
		if tonumber(match) == userId then
			return true
		end
	end
	return false
end

function useIsAnyOtherUserPartyVoiceEligible()
	local userId = Players.LocalPlayer and Players.LocalPlayer.UserId or 0
	local currentSquadSelector = useCurrentSquadSelector()
	local list = React.useMemo(function()
		if currentSquadSelector then
			return currentSquadSelector.members
		end
		return {}
	end, { currentSquadSelector })

	return React.useMemo(function(): boolean
		if userId ~= 0 then
			for _, item in ipairs(list) do
				if item.userId ~= userId and (item.partyVoiceEligible or getIsUserWhitelisted(item.userId)) then
					return true
				end
			end
		end

		return false
	end, { userId, list })
end

if not GetFFlagEnablePartyVoiceOnlyForEligibleUsers() then
	return function(): boolean
		return true
	end
end

return useIsAnyOtherUserPartyVoiceEligible