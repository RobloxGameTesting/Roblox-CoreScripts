local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local GamePermissions = require(parent.DataHydration.GamePermissions)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local permissions = table.freeze({
	canEdit = true,
	canEditOnBuild = true,
	canPublish = true,
	canMonetize = true,
	canViewAnalytics = true,
	canPreview = true,
	canAdvertise = true,
	canViewOnCreatorHub = true,
})

local permissions2 = table.freeze({
	canEdit = false,
	canEditOnBuild = false,
	canPublish = false,
	canMonetize = false,
	canViewAnalytics = false,
	canPreview = true,
	canAdvertise = false,
	canViewOnCreatorHub = true,
})

local v = table.freeze({ permissions = permissions, isLoading = false })
local v2 = table.freeze({ permissions = permissions2, isLoading = false })
local v3 = table.freeze({ permissions = permissions2, isLoading = true })

local function useGamePermissions(data)
	local gamePermissionsStore = data.gamePermissionsStore or GamePermissions.getGamePermissionsStore()
	local universeId = data.universeId
	local isNewGame = data.isNewGame == true

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if isNewGame or universeId == nil or universeId == 0 then
				return v
			end

			local fetchUniversePermissions = gamePermissionsStore.getAndFetchUniversePermissions(universeId)
			local permissions = fetchUniversePermissions.data(p)
			if permissions == nil then
				return if fetchUniversePermissions.status(p) == "Failed" then v2 else v3
			end
			return { permissions = permissions, isLoading = false }
		end)
	end, { gamePermissionsStore, universeId, isNewGame })

	local signalState = SignalsReact.useSignalState(computed)
	return signalState.permissions, signalState.isLoading
end

return useGamePermissions