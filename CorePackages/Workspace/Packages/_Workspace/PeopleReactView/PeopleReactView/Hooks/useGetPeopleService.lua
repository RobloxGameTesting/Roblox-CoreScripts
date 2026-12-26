local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local PeopleService = require(parent.PeopleService)

local function useGetPeopleService(p: string)
	local service = React.useMemo(function()
		return PeopleService.getService(p)
	end, {})

	return service
end

return useGetPeopleService