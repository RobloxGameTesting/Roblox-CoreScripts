local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local Responsive = require(parent.Responsive)
local useDeviceInsets = Responsive.useDeviceInsets

local AppNavBar = require(parent.AppNavBar)
local VisibilityControl = AppNavBar.VisibilityControl
local getScrollAwayEnabled = AppNavBar.getScrollAwayEnabled

local function useScrollAwayHeaderPosition(data)
	local headerHeightBinding = data.headerHeightBinding
	local v = data.enabled == true
		and getScrollAwayEnabled()
		and data.scrollAwayHeight ~= nil
		and data.scrollAwayHeight > 0
	local deviceInsets = useDeviceInsets()
	local top = deviceInsets.top
	return React.useMemo(function()
		if not v or not data.scrollAwayHeight then
			return UDim2.fromOffset(0, 0)
		end
		local scrollAwayHeight = data.scrollAwayHeight

		local v2 = if top > 0 and scrollAwayHeight > top then top - scrollAwayHeight else -math.huge

		local v3 = if headerHeightBinding ~= nil
			then headerHeightBinding
			else VisibilityControl.getHeaderBinding():map(function(value: number)
				return value * scrollAwayHeight
			end)
		return v3:map(function(value: number)
			return UDim2.new(0, 0, 0, math.max(value - scrollAwayHeight, v2))
		end)
	end, { v, data.scrollAwayHeight, top, headerHeightBinding })
end

return useScrollAwayHeaderPosition