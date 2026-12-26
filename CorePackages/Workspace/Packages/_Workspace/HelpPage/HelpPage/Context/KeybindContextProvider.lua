local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local KeybindContext = require(script.Parent.KeybindContext)
local BindingConfigs = require(parent.Configs.BindingConfigs)

local function fn(p)
	local groups = React.useState(BindingConfigs.ControlGroups)
	local controls = React.useState(BindingConfigs.Controls)

	return React.createElement(KeybindContext.Provider, {
		value = {
			groups = groups,
			controls = controls,
		},
	}, p.children)
end

return React.memo(fn)