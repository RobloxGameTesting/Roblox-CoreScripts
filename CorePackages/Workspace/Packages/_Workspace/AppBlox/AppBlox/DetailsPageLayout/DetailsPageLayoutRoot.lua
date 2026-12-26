local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)
local SharedFlags = require(parent.SharedFlags)
local Display = require(parent.Display)
local AppNavBar = require(parent.AppNavBar)
local View = Foundation.View
local withDefaults = Foundation.Utility.withDefaults
local useTokens = Foundation.Hooks.useTokens
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useDeviceInsets = Responsive.useDeviceInsets
local useNavBarSize = AppNavBar.useNavBarSize
local useNavBarPlacement = AppNavBar.useNavBarPlacement

local CompositionTags = require(parent.AppComposition).CompositionTags

local DetailsPageLayoutContext = require(script.Parent.DetailsPageLayoutContext)
local DetailsPageLayoutUtils = require(script.Parent.DetailsPageLayoutUtils)

local FFlagDetailsPageLayoutUseMeasuredSizeForInitialScroll = require(AppBlox.Flags.FFlagDetailsPageLayoutUseMeasuredSizeForInitialScroll)

local FFlagLuaAppMediaGalleryGamepadSupport = SharedFlags.FFlagLuaAppMediaGalleryGamepadSupport
local FFlagLuaAppEdpDirectionalGradientMidTransparency = SharedFlags.FFlagLuaAppEdpDirectionalGradientMidTransparency

local options = {
	testId = "app-blox-details-page",
	fullBleedAspectRatio = 16 / 9,
	fullBleedOverlapOffset = 180,
	reserveHeaderBarSpace = true,
}

local function DetailsPageLayoutRoot(props, ref)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()

	local result = withDefaults(props, options)
	local compositionLayoutTag = result.compositionLayoutTag or CompositionTags.Layout.Detail

	local fullBleedAspectRatio = result.fullBleedAspectRatio
	local fullBleedAspectRatio2 =
		if fullBleedAspectRatio ~= nil and fullBleedAspectRatio > 0 then fullBleedAspectRatio else 16 / 9

	local hasFullBleed = result.fullBleedContent ~= nil and not result.isFullscreen

	local hasHeader, setHasHeader = React.useBinding(false)
	local hasActions, setHasActions = React.useBinding(false)
	local actionBarHeight, setActionBarHeight = React.useBinding(0)

	local scale = tokens.Config.UI.Scale
	local fullBleedOverlapOffset = result.fullBleedOverlapOffset * scale
	local gradientTopBleedOffset =
		if result.gradientTopBleedOffset then result.gradientTopBleedOffset * scale else tokens.Size.Size_2000

	local sum = tokens.Size.Size_1000 + tokens.Padding.Large + tokens.Padding.Medium
	local breakpointXOrSmaller = Responsive.useBreakpointXOrSmaller(Responsive.Keys.Small)

	local headerBarHeight = if FFlagLuaAppMediaGalleryGamepadSupport
		then (if result.reserveHeaderBarSpace then (if breakpointXOrSmaller then sum else tokens.Size.Size_2000) else 0) + deviceInsets.top
		else (if breakpointXOrSmaller then sum else tokens.Size.Size_2000) + deviceInsets.top

	local fullscreenContent, setFullscreenContent = React.useState(nil)
	local isFullscreenOverlay = fullscreenContent ~= nil

	local onExitFullscreenOverlay, setOnExitFullscreenOverlay = React.useState(nil)

	local state, setState = React.useState(false)
	local stickyHeaderActive = not hasFullBleed or state or isFullscreenOverlay

	local navBarSize = useNavBarSize()
	local navBarPlacement = useNavBarPlacement()

	local result2 = React.useMemo(function()
		local viewportSize = Display.GetDisplayStore(false).getViewportSize(false)

		local x
		if navBarPlacement == AppNavBar.Placement.Left then
			x = math.max(0, viewportSize.X - navBarSize)
		else
			x = viewportSize.X
		end
		local vector2 = Vector2.new(x, viewportSize.Y)

		local initialScrollY
		if hasFullBleed then
			initialScrollY = DetailsPageLayoutUtils.computeInitialScrollYForSize(vector2, {
				fullBleedAspectRatio = fullBleedAspectRatio2,
				headerBarHeight = headerBarHeight,
				fullBleedOverlapOffset = fullBleedOverlapOffset,
				hasFullBleed = hasFullBleed,
				bannerBottomVisiblePercent = props.bannerBottomVisiblePercent,
			})
		else
			initialScrollY = 0
		end

		return { containerSize = vector2, initialScrollY = initialScrollY }
	end, {})
	local containerSize = result2.containerSize
	local initialScrollY = result2.initialScrollY

	local state2, setState2 = React.useBinding(containerSize)
	local state3, setState3 = React.useBinding(initialScrollY)
	local state4, setState4 = React.useBinding(0)
	local initialScrollY2, setInitialScrollY = React.useState(initialScrollY)
	local hasValidContainerSize, setHasValidContainerSize = React.useState(true)

	local ref2 = React.useRef(hasFullBleed and not FFlagDetailsPageLayoutUseMeasuredSizeForInitialScroll)

	local containerHeight = state2:map(function(vector2: Vector2)
		return vector2.Y
	end)

	local size = state2:map(function(vector2: Vector2)
		return UDim2.new(0, vector2.X, 0, vector2.X / fullBleedAspectRatio2)
	end)

	local contentTopOffset = state2:map(function(vector2: Vector2)
		if not hasFullBleed then
			return 0
		end
		return DetailsPageLayoutUtils.computeContentTopOffset(vector2.X, fullBleedAspectRatio2, headerBarHeight)
	end)

	local position = React.joinBindings({ contentTopOffset, state3 }):map(function(list): UDim2
		local item = list[1]
		local item2 = list[2]
		local yOffset = math.max(0, item + headerBarHeight - item2) / 2
		return UDim2.new(0.5, 0, 0, yOffset)
	end)

	local headerOpacity = React.joinBindings({ state3, contentTopOffset, state4 }):map(function(list): number
		local item = list[1]
		local item2 = list[2]
		local item3 = list[3]

		if item2 == 0 then
			local noBannerFadeParams = DetailsPageLayoutUtils.getNoBannerFadeParams(headerBarHeight)
			return math.clamp(item / noBannerFadeParams, 0, 1)
		end

		local headerFadeParams, v = DetailsPageLayoutUtils.getHeaderFadeParams(item2, item3, fullBleedOverlapOffset)
		return math.clamp((item - headerFadeParams) / v, 0, 1)
	end)

	local onAbsoluteSizeChanged = React.useCallback(
		function(guiObject)
			local absoluteSize = guiObject.AbsoluteSize
			setState2(absoluteSize)
			if absoluteSize.X > 0 and absoluteSize.Y > 0 then
				setHasValidContainerSize(true)
				if hasFullBleed and not ref2.current then
					ref2.current = true
					local initialScrollYForSize = DetailsPageLayoutUtils.computeInitialScrollYForSize(absoluteSize, {
						fullBleedAspectRatio = fullBleedAspectRatio2,
						headerBarHeight = headerBarHeight,
						fullBleedOverlapOffset = fullBleedOverlapOffset,
						hasFullBleed = hasFullBleed,
						bannerBottomVisiblePercent = props.bannerBottomVisiblePercent,
					})
					setInitialScrollY(initialScrollYForSize)
					setState3(initialScrollYForSize)
				end
			end
		end,
		{
			hasFullBleed,
			fullBleedAspectRatio2,
			headerBarHeight,
			fullBleedOverlapOffset,
			props.bannerBottomVisiblePercent,
			containerSize,
		}
	)

	local ref3 = React.useRef(0)
	local onCanvasSizeChanged = React.useCallback(function(current: number)
		if math.abs(current - ref3.current) > 0.5 then
			ref3.current = current
			setState4(current)
		end
	end, {})

	local onCanvasPositionChanged = React.useCallback(function(scrollingFrame)
		local y = scrollingFrame.CanvasPosition.Y
		setState3(y)

		if hasFullBleed then
			local value = contentTopOffset:getValue()
			local value2 = state4:getValue()

			local headerFadeParams, v = DetailsPageLayoutUtils.getHeaderFadeParams(
				value,
				value2,
				fullBleedOverlapOffset
			)
			setState(
				DetailsPageLayoutUtils.shouldShowStickyBar(
					y,
					value,
					headerFadeParams,
					v
				)
			)
		end
	end, { hasFullBleed, fullBleedOverlapOffset })

	local value = React.useMemo(
		function()
			return {
				hasFullBleed = hasFullBleed,
				hasHeader = hasHeader,
				setHasHeader = setHasHeader,
				hasActions = hasActions,
				setHasActions = setHasActions,
				isFullscreen = result.isFullscreen,
				headerBarHeight = headerBarHeight,
				actionBarHeight = actionBarHeight,
				setActionBarHeight = setActionBarHeight,
				onCanvasPositionChanged = onCanvasPositionChanged,
				contentTopOffset = contentTopOffset,
				fullBleedOverlapOffset = fullBleedOverlapOffset,
				gradientTopBleedOffset = gradientTopBleedOffset,
				gradientMidTransparency =
					if FFlagLuaAppEdpDirectionalGradientMidTransparency then result.gradientMidTransparency else nil,

				initialScrollY = initialScrollY2,
				hasValidContainerSize = hasValidContainerSize,
				disableFocusNavEngineScroll =
					if FFlagLuaAppMediaGalleryGamepadSupport then result.disableFocusNavEngineScroll else nil,

				containerHeight = containerHeight,
				headerOpacity = headerOpacity,
				stickyHeaderActive = stickyHeaderActive,
				onClose = result.onClose,
				testId = result.testId,
				onCanvasSizeChanged = onCanvasSizeChanged,
				isFullscreenOverlay = isFullscreenOverlay,
				setFullscreenContent = setFullscreenContent,
				onExitFullscreenOverlay = onExitFullscreenOverlay,
				setOnExitFullscreenOverlay = setOnExitFullscreenOverlay,
			}
		end,
		{
			hasFullBleed,
			result.isFullscreen,
			headerBarHeight,
			fullBleedOverlapOffset,
			gradientTopBleedOffset,
			if FFlagLuaAppEdpDirectionalGradientMidTransparency then result.gradientMidTransparency else nil,
			initialScrollY2,
			hasValidContainerSize,
			stickyHeaderActive,
			result.onClose,
			result.testId,
			containerHeight,
			headerOpacity,
			onCanvasPositionChanged,
			onCanvasSizeChanged,
			isFullscreenOverlay,
			onExitFullscreenOverlay,
			if FFlagLuaAppMediaGalleryGamepadSupport then result.disableFocusNavEngineScroll else nil,
		}
	)

	return React.createElement(
		DetailsPageLayoutContext.Provider,
		{ value = value },
		React.createElement(View, {
			tag = `size-full clip bg-surface-0 {compositionLayoutTag}`,
			stateLayer = { affordance = StateLayerAffordance.None },
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			ref = ref,
			selectionGroup = result.selectionGroup,
			testId = `{result.testId}--root`,
		}, {
			FullBleed = if hasFullBleed
				then React.createElement(View, {
					tag = "position-top-center anchor-top-center size-full clip",
					ZIndex = 0,
					testId = `{result.testId}--fullbleed`,
				}, {
					ParallaxFrame = React.createElement(View, {
						Position = position,
						Size = size,
						tag = "anchor-center-center clip",
					}, result.fullBleedContent),
				})
				else nil,

			Children = React.createElement(React.Fragment, nil, result.children),
			FullscreenOverlay = if isFullscreenOverlay
				then React.createElement(View, {
					Size = hasHeader:map(function(flag: boolean)
						return if flag then UDim2.new(1, 0, 1, -headerBarHeight) else UDim2.fromScale(1, 1)
					end),
					Position = hasHeader:map(function(flag: boolean)
						return if flag then UDim2.fromOffset(0, headerBarHeight) else UDim2.fromOffset(0, 0)
					end),
					ZIndex = 10,
					tag = "clip",
					testId = `{result.testId}--fullscreen-overlay`,
				}, fullscreenContent)
				else nil,
		})
	)
end

return React.memo(React.forwardRef(DetailsPageLayoutRoot))