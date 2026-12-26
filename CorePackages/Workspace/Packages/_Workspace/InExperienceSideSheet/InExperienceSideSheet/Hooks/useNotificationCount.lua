local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local parent = InExperienceSideSheet.Parent

local Chrome = require(parent.Chrome)
local React = require(parent.React)

local function useNotificationCount(event)
	local state, setState = React.useState(not event:isEmpty())
	local state2, setState2 = React.useBinding(event:get().value or 0)

	React.useEffect(function()
		event:connect(function(p)
			if event:isEmpty() then
				setState(false)
			else
				setState2(math.min(p.value, 99))
				setState(true)
			end
		end)
	end, { event })

	return state, state2
end

return useNotificationCount