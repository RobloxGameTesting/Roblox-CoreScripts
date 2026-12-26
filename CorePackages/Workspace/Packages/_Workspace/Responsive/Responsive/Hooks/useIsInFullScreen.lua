local parent = script:FindFirstAncestor("Responsive").Parent
local React = require(parent.React)
local RoactServiceTags = require(parent.RoactServiceTags)
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local function useIsInFullScreen()
	local roactService = useRoactService(RoactServiceTags.AppUserGameSettings)
	local state, setState = React.useState(roactService:InFullScreen())

	React.useEffect(function()
		setState(roactService:InFullScreen())
		local fullscreenChangedConnection = roactService.FullscreenChanged:Connect(function(flag: boolean)
			setState(flag)
		end)

		return function()
			fullscreenChangedConnection:Disconnect()
		end
	end, {})

	return state
end

return useIsInFullScreen