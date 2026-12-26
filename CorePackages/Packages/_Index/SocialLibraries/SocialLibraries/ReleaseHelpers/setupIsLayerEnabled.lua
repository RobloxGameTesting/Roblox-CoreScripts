local getDeepValue = require(script.Parent.Parent.Dictionary.getDeepValue)

return function(p)
	return function(options)
		local options2 = options or {}

		return getDeepValue(options2[p.layerName] or {}, p.variantName) or false
	end
end