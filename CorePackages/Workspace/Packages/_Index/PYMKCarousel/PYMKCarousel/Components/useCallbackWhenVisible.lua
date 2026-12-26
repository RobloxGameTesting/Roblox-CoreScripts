local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local parent = PYMKCarousel.Parent

local React = require(parent.React)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useNavigationFocus = require(parent.Navigation).useNavigationFocus
local SharedFlags = require(parent.SharedFlags)

local FFlagEnableOnScreenAPIIntegration = SharedFlags.FFlagEnableOnScreenAPIIntegration

local useIsRouteOnScreen =
	if FFlagEnableOnScreenAPIIntegration then require(parent.RobloxAppNavigation).useIsRouteOnScreen else nil

local defineFastInt = game:DefineFastInt("HomePagePYMKPercentageOfViewPortToStartFetch", 25)

local function fn()
	local vector = useSelector(function(p)
		return p.ScreenSize
	end)
	local y = useSelector(function(p)
		return p.TopBar.topBarHeight
	end)
	local result = useSelector(function(p)
		return p.GlobalGuiInset
	end)
	local result2 = React.useMemo(function()
		return {
			min = Vector2.new(0, y),
			max = Vector2.new(vector.X, vector.Y - result.bottom),
		}
	end, { y, vector, result })

	return result2
end

local function fn2(p, elementRef): boolean -- 2 equivalent calls inferred from this helper
	local current = elementRef and elementRef.current

	if not current then
		return false
	end

	local y = current.AbsolutePosition.Y
	local y2 = current.AbsolutePosition.Y + current.AbsoluteSize.Y

	local y3 = p.min.Y
	local y4 = p.max.Y
	local difference = y4 - y3
	local product = difference / 100 * defineFastInt

	return y > y3 - product and y2 < y4 + product
end

local function useCallbackWhenVisible(data)
	local elementRef = data.elementRef
	local scrollViewPositionChangedSignal = data.scrollViewPositionChangedSignal
	local callback = data.callback

	local v = if FFlagEnableOnScreenAPIIntegration then useIsRouteOnScreen() else useNavigationFocus()
	local result = fn()

	React.useEffect(
		function()
			if fn2(result, elementRef) and v then -- inferred equivalent call
				callback()
			end

			if scrollViewPositionChangedSignal then
				scrollViewPositionChangedSignal:connect(function()
					if fn2(result, elementRef) and v then -- inferred equivalent call
						callback()
					end
				end)
			end
		end,
		{
			elementRef,
			scrollViewPositionChangedSignal,
			v,
			result,
		}
	)
end

return useCallbackWhenVisible