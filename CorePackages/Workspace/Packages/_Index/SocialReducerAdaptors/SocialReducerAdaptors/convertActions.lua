local SocialReducerAdaptors = script:FindFirstAncestor("SocialReducerAdaptors")
local dependencies = require(SocialReducerAdaptors.dependencies)
local llama = dependencies.llama

return function(p, dict, p2)
	return function(p3, p4)
		p3 = p3 or p2

		local v = { p4 }
		local fn = dict[p4.type]
		if fn then
			v = fn(p4)
		end

		return llama.List.reduce(v, p, p3)
	end
end