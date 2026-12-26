local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local Roact = require(parent.Roact)

local function validateWithRefForwarding(forwardRefs)
	forwardRefs.forwardRef = forwardRefs[Roact.Ref]
	forwardRefs[Roact.Ref] = nil
	return forwardRefs
end

return validateWithRefForwarding