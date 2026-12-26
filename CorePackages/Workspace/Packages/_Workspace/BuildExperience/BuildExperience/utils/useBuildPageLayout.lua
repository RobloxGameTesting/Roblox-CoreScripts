local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AppNavBar = require(parent.AppNavBar)
local Foundation = require(parent.Foundation)

local useTokens = Foundation.Hooks.useTokens
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useNavBarPlacement = AppNavBar.useNavBarPlacement

local function useBuildPageLayout()
	local tokens = useTokens()
	local navBarPlacement = useNavBarPlacement()
	local result = useSelector(function(p)
		return p.TabBarVisible
	end)

	return {
		tokens = tokens,
		topBarHeight = 56 * tokens.Config.UI.Scale,
		shouldIncludeBottomBar = navBarPlacement == AppNavBar.Placement.Bottom and result ~= false,
	}
end

return useBuildPageLayout