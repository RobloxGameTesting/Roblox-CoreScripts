local StyleTypes = require(script.Parent.StyleTypes)

return function(a, b): boolean
	if a == nil or b == nil then
		return false
	end

	return a.Color.Surface.Surface_0.Color3 ~= b.Color.Surface.Surface_0.Color3
		or a.Color.Surface.Surface_100.Color3 ~= b.Color.Surface.Surface_100.Color3
		or a.Color.Surface.Surface_200.Color3 ~= b.Color.Surface.Surface_200.Color3
		or a.Color.Surface.Surface_300.Color3 ~= b.Color.Surface.Surface_300.Color3
end