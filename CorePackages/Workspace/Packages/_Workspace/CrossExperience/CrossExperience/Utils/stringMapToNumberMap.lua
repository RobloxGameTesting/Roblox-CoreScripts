local CrossExperience = script:FindFirstAncestor("CrossExperience")
local dependencies = require(CrossExperience.dependencies)

local Cryo = dependencies.Cryo

return function(dict)
	local result = {}
	if dict ~= nil then
		local list = Cryo.Dictionary.keys(dict)
		for _, item in ipairs(list) do
			local key = tonumber(item)
			if key then
				result[key] = dict[item]
			end
		end
	end
	return result
end