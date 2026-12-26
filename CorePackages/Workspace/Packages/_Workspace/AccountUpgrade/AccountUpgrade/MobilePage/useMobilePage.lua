local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local Responsive = require(parent.Responsive)

local function useMobilePage()
	local breakpointXOrSmaller = Responsive.useBreakpointXOrSmaller(Responsive.Keys.Small)
	return breakpointXOrSmaller
end

return useMobilePage