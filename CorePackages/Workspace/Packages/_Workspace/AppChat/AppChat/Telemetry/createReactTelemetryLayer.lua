local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)

local function createReactTelemetryLayer(p, p2)
	local context = React.createContext(function()
		return Cryo.Dictionary.union({}, p2)
	end)

	local function Provider(props)
		local context2 = React.useContext(p)
		local value = React.useCallback(function()
			local value = props.value
			if typeof(value) == "function" then
				value = value()
			end
			return Cryo.Dictionary.union(context2(), value)
		end, { context2, props.value })

		return React.createElement(context.Provider, { value = value }, props.children)
	end

	return {
		Context = context,
		Provider = Provider,
	}
end

return createReactTelemetryLayer