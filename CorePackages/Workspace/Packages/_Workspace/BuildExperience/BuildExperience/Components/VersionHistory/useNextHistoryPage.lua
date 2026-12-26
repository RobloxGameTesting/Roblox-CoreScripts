local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local PlaceVersionHistory = require(parent.DataHydration.PlaceVersionHistory)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local function useNextHistoryPage(p, p2: number, p3)
	local nextCursor = if p3 ~= nil and p3.hasMore then p3.nextCursor else nil
	local signalState = SignalsReact.useSignalState(p.getIsFetchingMoreHistory(p2))
	local state, setState = React.useState(nil)

	return React.useCallback(function()
		if nextCursor == nil or nextCursor == state or signalState then
			return
		end
		local nextCursor2 = nextCursor
		p.fetchMoreHistory(p2, nextCursor2):catch(function()
			setState(nextCursor2)
		end)
	end, { p, p2, nextCursor, state, signalState })
end

return useNextHistoryPage