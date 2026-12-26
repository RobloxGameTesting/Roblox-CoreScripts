local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local ScreenRegion = require(script.Parent.ScreenRegion)
local ScreenRegionKind = require(script.Parent.ScreenRegionKind)
local ScreenRegionProvider = require(script.Parent.ScreenRegionProvider)

local ScreenRegionContext = ScreenRegionProvider.ScreenRegionContext

local count = 0

local options = {
	isVisible = false,
	isDismissed = false,
}

local function useRegionEntry(name, data)
	local screenRegion = React.useContext(ScreenRegionContext)
	local result = React.useMemo(function()
		count += 1
		return count
	end, {})
	local state, setState = React.useState(options)

	React.useLayoutEffect(function()
		if screenRegion == nil or name == nil then
			return nil
		end
		screenRegion.register(name, result, data.kind, setState)
		return function()
			screenRegion.unregister(name, result)
		end
	end, { screenRegion, name, result, data.kind })

	React.useLayoutEffect(
		function()
			if screenRegion ~= nil and name ~= nil then
				screenRegion.update(name, result, {
					isOpen = data.isOpen,
					isMounted = data.isMounted,
					claimKey = data.claimKey,
					priority = data.priority,
				})
			end
		end,
		{
			screenRegion,
			name,
			result,
			data.kind,
			data.isOpen,
			data.isMounted,
			data.claimKey,
			data.priority,
		}
	)

	if screenRegion == nil or name == nil then
		return { isVisible = data.isOpen, isDismissed = false }
	end
	return state
end

return useRegionEntry