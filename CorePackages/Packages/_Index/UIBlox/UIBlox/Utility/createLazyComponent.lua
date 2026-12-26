local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Cryo = require(parent3.Cryo)
local React = require(parent3.React)

local function createLazyComponent(callback)
	return React.forwardRef(function(p, ref)
		return React.createElement(
			callback(),
			Cryo.Dictionary.join(p, { ref = ref })
		)
	end)
end

return createLazyComponent