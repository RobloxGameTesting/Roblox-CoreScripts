local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetBuildUserHistoryStore = require(BuildExperience.Stores.GetBuildUserHistoryStore)

local useSignalState = SignalsReact.useSignalState

local function useIsNewBuildUser(p)
	local v = p or GetBuildUserHistoryStore()

	React.useEffect(function()
		v.refresh()
	end, { v })

	return useSignalState(v.getIsNewBuildUser)
end

return useIsNewBuildUser