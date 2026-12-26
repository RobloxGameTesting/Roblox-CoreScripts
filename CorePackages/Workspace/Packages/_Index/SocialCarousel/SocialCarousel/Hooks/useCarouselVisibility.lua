local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useNavigationFocus = require(parent.Navigation).useNavigationFocus

local FFlagEnableOnScreenAPIIntegration = require(parent.SharedFlags).FFlagEnableOnScreenAPIIntegration

local useIsRouteOnScreen =
	if FFlagEnableOnScreenAPIIntegration then require(parent.RobloxAppNavigation).useIsRouteOnScreen else nil

local useScreenSize = RobloxAppHooks.useScreenSize

local function useCarouselVisibility(flag: boolean, p)
	local v = if FFlagEnableOnScreenAPIIntegration then useIsRouteOnScreen() else useNavigationFocus()
	local screenSize = useScreenSize()

	return React.useCallback(function(): boolean
		if not flag or not v then
			return false
		end

		local current = if p then p.current else nil
		if not current then
			return false
		end

		local y = current.AbsolutePosition.Y
		local y2 = y + current.AbsoluteSize.Y

		return y2 > 0 and y < screenSize.Y
	end, { p, flag, v, screenSize })
end

return useCarouselVisibility