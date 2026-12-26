-- 3 of 3 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local Packages = srcWorkspace.Parent

local React = require(Packages.React)

local function setAndForwardRef(ref_)
	local getForwardedRef, setLocalRef = ref_.getForwardedRef, ref_.setLocalRef
	return function(ref)
		local forwardedRef = getForwardedRef()
		setLocalRef(ref)

		if typeof(forwardedRef) == "function" then
			forwardedRef(ref)
		elseif typeof(forwardedRef) == "table" then
			forwardedRef.current = ref
		end
	end
end

return setAndForwardRef