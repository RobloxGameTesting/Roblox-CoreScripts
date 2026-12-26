local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Types = require(Foundation.Components.Types)

local function useBindable(p)
	local state, setState = React.useBinding(nil)

	if ReactIs.isBinding(p) then
		return p
	end
	setState(p)
	return state
end

return useBindable