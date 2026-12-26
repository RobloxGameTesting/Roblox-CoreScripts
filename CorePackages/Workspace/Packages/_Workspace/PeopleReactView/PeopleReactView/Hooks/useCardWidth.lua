local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)

local calculateCardLayout = require(PeopleReactView.Utils.calculateCardLayout)

local function useCardWidth()
	local state, setState = React.useBinding(0)

	local callback = React.useCallback(
		function(p: number, p2: number, p3: number)
			local cardLayout = calculateCardLayout(p, p2, p3)
			setState(cardLayout)
			return cardLayout
		end,
		{}
	)

	return state, callback
end

return useCardWidth