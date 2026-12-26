-- 1 of 1 functions is the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and takes its names from there

local function resolveDefaultProps(Component, baseProps)
	if Component and typeof(Component) == "table" and Component.defaultProps then
		local props = table.clone(baseProps)
		local defaultProps = Component.defaultProps
		for propName, _ in defaultProps do
			if props[propName] == nil then
				props[propName] = defaultProps[propName]
			end
		end
		return props
	end
	return baseProps
end

return { resolveDefaultProps = resolveDefaultProps }