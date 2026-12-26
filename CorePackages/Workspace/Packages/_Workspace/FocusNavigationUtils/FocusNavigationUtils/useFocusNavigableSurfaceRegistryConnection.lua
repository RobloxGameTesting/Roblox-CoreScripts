local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent
local React = require(parent.React)

local FocusNavigableSurfaceRegistry = require(FocusNavigationUtils.FocusNavigableSurfaceRegistry)
local useRegisterFocusNavigableSurface = FocusNavigableSurfaceRegistry.useRegisterFocusNavigableSurface
local useDeRegisterFocusNavigableSurface = FocusNavigableSurfaceRegistry.useDeRegisterFocusNavigableSurface
local FocusNavigableSurfaceIdentifierEnum = require(FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum)

local function useFocusNavigableSurfaceRegistryConnection(p, registry, flag: boolean?)
	local registerFocusNavigableSurface = useRegisterFocusNavigableSurface()
	local deRegisterFocusNavigableSurface = useDeRegisterFocusNavigableSurface()

	local v = p ~= nil and (flag == nil or flag)
	React.useEffect(function()
		if v then
			registerFocusNavigableSurface(registry, p)
		else
			deRegisterFocusNavigableSurface(registry, p)
		end

		return function()
			deRegisterFocusNavigableSurface(registry, p)
		end
	end, { v, registry, p })
end

return useFocusNavigableSurfaceRegistryConnection