local ReactUtils = script:FindFirstAncestor("ReactUtils")

local parent = ReactUtils.Parent
local React = require(parent.React)

local LUAU_ANALYZE_ERROR = require(ReactUtils.LUAU_ANALYZE_ERROR)

local function useStackState(options)
	local ref = React.useRef(options or {})
	assert(ref.current ~= nil, LUAU_ANALYZE_ERROR)

	local size, setSize = React.useState(#ref.current)

	local push = React.useCallback(function(p)
		table.insert(ref.current, p)
		setSize(#ref.current)
	end, {})

	local pop = React.useCallback(function()
		local v = table.remove(ref.current)
		setSize(#ref.current)
		return v
	end, {})

	local getTop = React.useCallback(function()
		return ref.current[#ref.current]
	end, {})

	local clear = React.useCallback(function()
		table.clear(ref.current)
		setSize(0)
	end, {})

	return {
		push = push,
		pop = pop,
		getTop = getTop,
		clear = clear,
		size = size,
	}
end

return useStackState