local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local tutils = dependencies.tutils
local llama = dependencies.llama

return function(p)
	if llama.isEmpty(p) then
		return "{}"
	end

	local text = string.gsub(" args: " .. tutils.toString(p), "%s+", " ")
	return text
end