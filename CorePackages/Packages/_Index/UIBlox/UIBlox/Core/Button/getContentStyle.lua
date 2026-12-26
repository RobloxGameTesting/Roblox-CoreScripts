local parent = script.Parent
local parent2 = parent.Parent

local ControlState = require(parent2.Control.Enum.ControlState)

return function(keys, key, p)
	local key2 = keys[key] or keys[ControlState.Default]

	local state = {
		Color = p.Theme[key2].Color,
		Transparency = p.Theme[key2].Transparency,
	}

	if key == ControlState.Disabled or key == ControlState.Pressed then
		state.Transparency = 0.5 * state.Transparency + 0.5
	end

	return state
end