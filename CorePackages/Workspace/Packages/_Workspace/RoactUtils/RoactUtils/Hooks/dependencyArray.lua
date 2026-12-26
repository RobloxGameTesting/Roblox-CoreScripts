local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local Symbol = require(parent.AppCommonLib).Symbol

local NilDependency = Symbol.named("NilDependency")

local function dependencyArray(...)
	local result = {}
	local count = select("#", ...)
	for i = 1, count do
		local v = select(i, ...)
		if v == nil then
			v = NilDependency
		end
		result[i] = v
	end
	return result
end

return dependencyArray