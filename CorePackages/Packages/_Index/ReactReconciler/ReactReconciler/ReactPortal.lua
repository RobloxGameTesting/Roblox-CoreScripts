-- 2 of 2 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent

local REACT_PORTAL_TYPE = require(Packages.Shared).ReactSymbols.REACT_PORTAL_TYPE

local ReactTypes = require(Packages.Shared)

local function createPortal(children, containerInfo, implementation, key: string?)
	if key ~= nil then
		key = tostring(key)
	end
	return {
		["$$typeof"] = REACT_PORTAL_TYPE,
		key = key,
		children = children,
		containerInfo = containerInfo,
		implementation = implementation,
	}
end

return { createPortal = createPortal }