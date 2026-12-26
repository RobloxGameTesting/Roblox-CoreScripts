local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent
local React = require(parent.React)
local OpenGameDetails = require(parent.GameDetail).OpenGameDetails
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useNavigation = require(parent.Navigation).useNavigation
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking

local function useNavigateToGameDetails()
	local dispatch = useDispatch()
	local current = useNavigation()
	local roactService = useRoactService(RoactNetworking)

	local ref = React.useRef(current)
	ref.current = current
	return React.useCallback(function(p: string, p2)
		dispatch(OpenGameDetails(p, ref.current, p2, roactService))
	end, { dispatch, roactService })
end

return useNavigateToGameDetails