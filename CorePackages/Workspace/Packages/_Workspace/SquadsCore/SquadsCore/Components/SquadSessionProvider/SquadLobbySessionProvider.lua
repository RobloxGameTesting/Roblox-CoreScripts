local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local SessionService = game:GetService("SessionService")

local Logger = require(SquadsCore.Logger)

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local SquadLocationEnum = require(SquadsCore.Enums.SquadLocationEnum)
local SquadRootViewType = require(SquadsCore.Enums.SquadRootViewType)
local SquadViewFlags = require(SquadsCore.Components.SquadExternalContractProvider.SquadViewFlags)

local React = require(parent.React)
local RobloxAppSessionization = require(parent.RobloxAppSessionization)

local SessionType = RobloxAppSessionization.SessionType

local context = React.createContext({
	updateMetadata = function() end,
})

local function provider(p)
	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local squadViewFlags = squadExternalContract.useSquadViewFlags()
	local squadRootView = squadExternalContract.useSquadRootView()

	local info = if squadExternalContract.squadLocation == SquadLocationEnum.InExperience
		then SessionType.StructuralIdentifier.SquadLobbyPageInExpSessionInfo
		else SessionType.StructuralIdentifier.SquadLobbyPageUASessionInfo
	local flag = bit32.band(squadViewFlags, SquadViewFlags.SquadLobby) ~= 0 and squadRootView ~= SquadRootViewType.None

	local callback = React.useCallback(function()
		local level1 = SessionType.StructuralIdentifier.Level1
		if level1 and SessionService:SessionExists(level1) and not SessionService:SessionExists(info) then
			SessionService:SetSession(level1, info, info)
		end
	end, { info, squadExternalContract.squadLocation })

	local callback2 = React.useCallback(function()
		if SessionService:SessionExists(info) then
			SessionService:RemoveSession(info)
		end
	end, { info })

	local updateMetadata = React.useCallback(function(a, b)
		if SessionService:SessionExists(info) then
			SessionService:SetMetadata(info, a, b)
		else
			Logger:warning(
				"Squad {} session does not exist, cannot update metadata with key {}, value {}",
				info,
				a,
				b
			)
		end
	end, { info })

	React.useEffect(function()
		if flag then
			callback()

			return function()
				callback2()
			end
		end

		return function() end
	end, { flag, callback, callback2 })

	return React.createElement(context.Provider, {
		value = { updateMetadata = updateMetadata },
	}, p.children)
end

return {
	Context = context,
	Provider = provider,
}