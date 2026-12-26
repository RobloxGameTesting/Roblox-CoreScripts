local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)

function getOrSet(current, key, callback, ...)
	local set = current[key]
	if not set then
		set = callback(...)
		current[key] = set
	end
	return set
end

function useVariantsState()
	local ref = React.useRef({})
	local ref2 = React.useRef(nil)
	return React.useCallback(
		function(p: string, callback, current)
			if ref2.current ~= current then
				table.clear(ref.current)
				ref2.current = current
			end
			return getOrSet(ref.current, p, callback, current)
		end,
		{}
	)
end

local context = React.createContext(nil)

function useVariants(p: string, callback, p2)
	local context2 = React.useContext(context)
	if context2 == nil then
		error("VariantsContext hasn't been instantiated")
	end
	return context2(p, callback, p2)
end

return {
	useVariants = useVariants,
	useVariantsState = useVariantsState,
	Provider = context.Provider,
}