local useLazyRef = require(script.Parent.useLazyRef)

local function useInitializedValue(callback)
	local lazyRef = useLazyRef(callback)
	return lazyRef.current
end

return useInitializedValue