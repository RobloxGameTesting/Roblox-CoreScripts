local UniversalAppGetPolicy = require(script.Parent.UniversalAppGetPolicy)
local AppFeaturePolicies = require(script.Parent.AppFeaturePolicies)

return function()
	local v = UniversalAppGetPolicy.read() or {}
	return AppFeaturePolicies(v)
end