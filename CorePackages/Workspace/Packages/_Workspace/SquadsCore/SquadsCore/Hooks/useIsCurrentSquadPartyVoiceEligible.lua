local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local useCurrentSquadParentChannelId = require(SquadsCore.Hooks.useCurrentSquadParentChannelId)

local React = require(parent.React)

local GetFFlagEnablePartyVoiceOnlyForUnfilteredThreads = require(SquadsCore.Flags.GetFFlagEnablePartyVoiceOnlyForUnfilteredThreads)

function useIsCurrentSquadPartyVoiceEligible()
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local currentSquadParentChannelId = useCurrentSquadParentChannelId() or ""

	return squadExternalContract.useParentChannelIsPartyVoiceEligible(currentSquadParentChannelId)
end

if not GetFFlagEnablePartyVoiceOnlyForUnfilteredThreads() then
	return function(): boolean
		return true
	end
end

return useIsCurrentSquadPartyVoiceEligible