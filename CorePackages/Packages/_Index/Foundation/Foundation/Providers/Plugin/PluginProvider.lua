local Foundation = script:FindFirstAncestor("Foundation")

local parent = Foundation.Parent
local React = require(parent.React)

local PluginContext = require(script.Parent.PluginContext)

local function PluginProvider(props)
	return React.createElement(PluginContext.Provider, {
		value = props.plugin or React.None,
	}, props.children)
end

return PluginProvider