local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)

local function useTextFieldValue(value: string?, callback)
	local state, setState = React.useState(value or "")
	local ref = React.useRef(state)

	local onChanged = React.useCallback(function(current: string)
		ref.current = current
		setState(current)
		callback(current)
	end, { callback })

	return {
		value = state,
		valueRef = ref,
		onChanged = onChanged,
	}
end

return useTextFieldValue