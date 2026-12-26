local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local function useScrollbarOffset(a: Vector2, b: Vector2): number
	local state, setState = React.useState(false)

	React.useEffect(function()
		if a.Y > b.Y then
			setState(true)
		else
			setState(false)
		end
	end, { a, b })

	return if state then 16 else 0
end

return useScrollbarOffset