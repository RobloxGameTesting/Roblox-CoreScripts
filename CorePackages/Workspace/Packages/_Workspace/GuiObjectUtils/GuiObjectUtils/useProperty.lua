local GuiObjectUtils = script:FindFirstAncestor("GuiObjectUtils")
local parent = GuiObjectUtils.Parent

local React = require(parent.React)

local function getRefValue(value) -- 3 equivalent calls inferred from this helper
	if typeof(value) == "table" then
		return value.current
	end
	return value
end

local function useProperty(instance, propertyName: string)
	local refValue = getRefValue(instance) -- inferred equivalent call
	local state, setState = React.useState(function()
		return if refValue then refValue[propertyName] else nil
	end)

	local callback = React.useCallback(function()
		local refValue = getRefValue(instance) -- inferred equivalent call
		if refValue then
			local entry = refValue[propertyName]
			setState(entry)
		end
	end, { instance, propertyName })

	React.useEffect(function()
		local connection
		local refValue = getRefValue(instance) -- inferred equivalent call
		if refValue then
			connection = refValue:GetPropertyChangedSignal(propertyName):Connect(callback)

			callback()
		end

		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, { refValue, propertyName, callback })

	return state
end

return useProperty