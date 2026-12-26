local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)

local function isSelectionWithin(ancestor, flag: boolean, instance): boolean -- 1 equivalent call inferred from this helper
	return flag or instance ~= nil and instance:IsDescendantOf(ancestor)
end

local function useDescendantSelected()
	local state, setState = React.useState(nil)
	local state2, setState2 = React.useState(false)
	local callback = React.useCallback(function(p)
		setState(p)
	end, {})

	React.useEffect(function()
		setState2(false)
		if not state then
			return
		end

		local selectionChangedConnection = state.SelectionChanged:Connect(
			function(flag: boolean, _, instance)
				setState2(isSelectionWithin(state, flag, instance)) -- inferred equivalent call
			end
		)

		return function()
			selectionChangedConnection:Disconnect()
		end
	end, { state })

	return state2, callback
end

return { useDescendantSelected = useDescendantSelected }