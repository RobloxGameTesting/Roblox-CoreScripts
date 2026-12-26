local parent = script:FindFirstAncestor("UsageTracker").Parent
local ReactIs = require(parent.ReactIs)

local function isReactComponent(value): boolean
	local success, result = pcall(ReactIs.isValidElementType, value)
	if success and result then
		if typeof(value) == "function" then
			local info, line = debug.info(value, "a")
			local isUse = string.sub(debug.info(value, "n"), 1, 3) == "use"

			if info == 1 and not line and not isUse then
				return true
			end
		elseif typeof(value) == "table" then
			return true
		end
	end
	return false
end

return isReactComponent