local RobloxAppHooks = script:FindFirstAncestor("RobloxAppHooks")
local parent = RobloxAppHooks.Parent
local React = require(parent.React)
local RoactServices = require(parent.RoactServices)
local RoactServicesContext = RoactServices.RoactServicesContext

local function useRoactService(p)
	local roactServices = React.useContext(RoactServicesContext)

	return (p.get(roactServices))
end

return useRoactService