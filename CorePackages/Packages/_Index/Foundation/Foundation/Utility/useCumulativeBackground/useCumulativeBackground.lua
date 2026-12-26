local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local Types = require(Foundation.Components.Types)

local useBindable = require(Foundation.Utility.useBindable)

local function useCumulativeBackground(a, b)
	local bindable = useBindable(a)
	local bindable2 = useBindable(b)

	return React.joinBindings({ bindable, bindable2 }):map(function(list)
		return {
			Color3 = list[2].Color3:Lerp(list[1].Color3, list[2].Transparency),
			Transparency = 0,
		}
	end)
end

return useCumulativeBackground