local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local dependencies = require(Squads.dependencies)

local React = dependencies.React

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local function SquadComponentAccessWrapper(props)
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local parentChannelHasSquadAccess = squadExternalContract.useParentChannelHasSquadAccess(props.parentChannelId)

	local appPolicy = useAppPolicy(function(p)
		return p.getCanAccessParty()
	end)

	return if appPolicy and parentChannelHasSquadAccess then props.children else nil
end

return SquadComponentAccessWrapper