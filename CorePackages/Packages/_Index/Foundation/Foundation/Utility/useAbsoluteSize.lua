local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local function useAbsoluteSize(path)
	local state, setState = React.useState(Vector2.zero)

	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
		if path then
			path(guiObject)
		end
	end, { path })

	return state, callback
end

return useAbsoluteSize