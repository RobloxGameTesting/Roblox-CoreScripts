local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local function createUseModalNavigation(p)
	return function()
		local context = React.useContext(p)

		return {
			closeAffordanceRef = context.closeAffordanceRef,
			setContentStartRef = context.setContentStartRef,
		}
	end
end

return createUseModalNavigation