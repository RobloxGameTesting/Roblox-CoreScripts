local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local React = require(SduiCoreSystem.Parent.React)

local function cloneWithLocalProps(props, items)
	local props2 = props.props
	local componentConfig = props2.componentConfig
	if componentConfig and componentConfig.__isClientBinding then
		local clone = table.clone(props2.extraLocalProps or {})
		for k, item in items do
			clone[k] = item
		end
		return React.cloneElement(props, { extraLocalProps = clone })
	end
	return React.cloneElement(props, items)
end

return cloneWithLocalProps