local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local calculateCardLayout = require(PeopleReactView.Utils.calculateCardLayout)
local getPersonCardHeight = require(PeopleReactView.Utils.getPersonCardHeight)

local FFlagDeferPeoplePageContentsBesideSideSheet = require(parent.SharedFlags).FFlagDeferPeoplePageContentsBesideSideSheet

local function useCardLayoutValues()
	local tokens = useTokens()

	local state, setState = React.useBinding(0)
	local state2, setState2 = React.useBinding(0)
	local state3, setState3 = React.useBinding(0)

	local callback = React.useCallback(
		function(p: number, p2: number, p3: number)
			local cardLayout, v = calculateCardLayout(p, p2, p3)
			setState3(v)
			setState(cardLayout)
			setState2(
				if FFlagDeferPeoplePageContentsBesideSideSheet then getPersonCardHeight(cardLayout, tokens) else cardLayout + tokens.Size.Size_1400
			)
			return cardLayout
		end,
		if FFlagDeferPeoplePageContentsBesideSideSheet then { tokens } else { tokens.Size.Size_1400 }
	)

	return state, state2, state3, callback
end

return useCardLayoutValues