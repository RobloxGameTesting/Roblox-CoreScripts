local ReactUtils = script:FindFirstAncestor("ReactUtils")

local parent = ReactUtils.Parent
local React = require(parent.React)

local useDebounce = require(script.Parent.useDebounce)

local function useDebouncedState(p, p2: number?)
	local state, setState = React.useState(p)

	local debounce = useDebounce(state, p2)

	return debounce, setState
end

return useDebouncedState