local Foundation = script:FindFirstAncestor("Foundation")

local withDefaults = require(Foundation.Utility.withDefaults)

local useInputGroup = require(script.Parent.useInputGroup)

local function useInputGroupDefaults(a, b)
	local inputGroup = useInputGroup()

	return withDefaults(a, withDefaults(inputGroup, b))
end

return useInputGroupDefaults