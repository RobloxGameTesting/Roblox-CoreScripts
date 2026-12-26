local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local ReactUtils = require(parent.ReactUtils)
local useRefCache = ReactUtils.useRefCache

local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local Dot = require(script.Parent.Dot)
local getCarouselIndicatorDotsConfig = require(script.Parent.getCarouselIndicatorDotsConfig)

local function getDotCenter(dots, p: number, size_100: number)
	local v = math.max(#dots - 1, 0) * size_100
	local sum = 0

	for i, dot in dots do
		v += dot.size

		if i < p then
			sum += dot.size + size_100
		elseif i == p then
			sum += dot.size / 2
		end
	end

	return sum - v / 2
end

local options = {
	page = 1,
	count = 5,
	testId = "--foundation-carousel-indicator",
}

local function CarouselIndicator(p, p2)
	local result = withDefaults(p, options)
	local tokens = useTokens()
	local count = result.count
	local size_100 = tokens.Size.Size_100
	local size_200 = tokens.Size.Size_200
	local size_100_2 = tokens.Size.Size_100
	local clamped = math.min(5, count)
	local xOffset = clamped * size_200 + (clamped - 1) * size_100

	local carouselIndicatorDotsConfig = React.useMemo(function()
		return getCarouselIndicatorDotsConfig(size_200, size_100_2, result.page, count)
	end, { size_200, size_100_2, result.page, count })

	local ref = React.useRef(nil)

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)
	local refCache = useRefCache()

	local result2 = React.useMemo(function()
		return {
			easingStyle = tokens.Ease.StandardOut,
			duration = tokens.Time.Time_200,
		}
	end, { tokens })

	React.useEffect(function()
		local current = ref.current
		ref.current = carouselIndicatorDotsConfig

		if
			current
			and current.count == carouselIndicatorDotsConfig.count
			and current.page ~= carouselIndicatorDotsConfig.page
		then
			local pageDifference = carouselIndicatorDotsConfig.page - current.page
			local clamped = math.clamp(current.activeVisibleIndex + pageDifference, 1, #current.dots)
			local dotCenter = getDotCenter(current.dots, clamped, size_100)
			local dotCenter2 = getDotCenter(
				carouselIndicatorDotsConfig.dots,
				carouselIndicatorDotsConfig.activeVisibleIndex,
				size_100
			)
			local difference = dotCenter - dotCenter2

			fn(ReactOtter.ease(0, {
				easingStyle = result2.easingStyle,
				duration = result2.duration,
				startingValue = animatedBinding:getValue() + difference,
			}))
		else
			fn((ReactOtter.instant(0)))
		end
	end, { carouselIndicatorDotsConfig, size_100, result2 })

	local colorEaseConfig = React.useMemo(function()
		return {
			easingStyle = tokens.Ease.Linear,
			duration = tokens.Time.Time_100,
		}
	end, { tokens })

	local scaleEaseConfig = React.useMemo(function()
		return {
			easingStyle = tokens.Ease.StandardOut,
			duration = tokens.Time.Time_300,
		}
	end, { tokens })

	React.useImperativeHandle(p2, function()
		if not result.onActivated then
			return nil
		end

		local page

		for _, dot in carouselIndicatorDotsConfig.dots do
			if not dot.isActive then
				page = dot.page
				break
			end
		end

		return if page then refCache[page].current else nil
	end, { refCache, carouselIndicatorDotsConfig.dots, result.onActivated })

	local children = {}
	for layoutOrder, dot in carouselIndicatorDotsConfig.dots do
		local dot2 = carouselIndicatorDotsConfig.dots[layoutOrder - 1]
		local dot3 = carouselIndicatorDotsConfig.dots[layoutOrder + 1]
		local dot4
		if dot2 and dot2.isActive then
			dot4 = carouselIndicatorDotsConfig.dots[layoutOrder - 2]
		else
			dot4 = dot2
		end

		local dot5 = if dot3 and dot3.isActive then carouselIndicatorDotsConfig.dots[layoutOrder + 2] else dot3

		children[`Page{dot.page}`] = React.createElement(Dot, {
			LayoutOrder = layoutOrder,
			scale = dot.size / size_200,
			isActive = dot.isActive,
			maxSize = size_200,
			page = dot.page,
			scaleEaseConfig = scaleEaseConfig,
			colorEaseConfig = colorEaseConfig,
			onActivated = if dot.isActive then nil else result.onActivated,
			Selectable = not dot.isActive and result.onActivated ~= nil,
			NextSelectionUp = result.NextSelectionUp,
			NextSelectionDown = result.NextSelectionDown,
			NextSelectionLeft = if dot4 == nil then result.NextSelectionLeft else refCache[dot4.page],
			NextSelectionRight = if dot5 == nil then result.NextSelectionRight else refCache[dot5.page],
			ref = refCache[dot.page],
			testId = `{result.testId}--page-{dot.page}`,
		})
	end

	local layout = React.useMemo(function()
		return {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, size_100),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}
	end, { size_100 })

	return React.createElement(
		View,
		withCommonProps(result, { tag = "auto-xy" }),
		{
			Dots = React.createElement(View, {
				tag = "auto-y",
				Size = UDim2.fromOffset(xOffset, 0),
				layout = layout,
				Position = animatedBinding:map(function(xOffset)
					return UDim2.fromOffset(xOffset, 0)
				end),
				testId = `{result.testId}--dots`,
			}, children),
		}
	)
end

return React.memo(React.forwardRef(CarouselIndicator))