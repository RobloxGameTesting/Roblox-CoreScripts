local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local getEditableInstanceFromContext = require(Package.util.getEditableInstanceFromContext)

return function(p, p2: string, p3)
	local editableInstance, v = getEditableInstanceFromContext(p, p2, p3.editableImages, p3)
	if not editableInstance then
		return false
	end

	return true, v
end