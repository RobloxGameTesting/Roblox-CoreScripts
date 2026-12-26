local types = require(script.Parent.types)

local function getRootNavigation(dangerouslyGetParent)
	local dangerouslyGetParent2 = dangerouslyGetParent._dangerouslyGetParent()
	return if dangerouslyGetParent2 then getRootNavigation(dangerouslyGetParent2) else dangerouslyGetParent
end

return getRootNavigation