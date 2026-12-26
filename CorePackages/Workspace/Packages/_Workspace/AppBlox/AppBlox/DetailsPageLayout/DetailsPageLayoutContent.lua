local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ReactUtils = require(parent.ReactUtils)
local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppMediaGalleryGamepadSupport = SharedFlags.FFlagLuaAppMediaGalleryGamepadSupport
local FFlagLuaAppEdpDirectionalGradientMidTransparency = SharedFlags.FFlagLuaAppEdpDirectionalGradientMidTransparency

local ScrollView = Foundation.ScrollView
local View = Foundation.View

local DetailsPageLayoutContext = require(script.Parent.DetailsPageLayoutContext)
local DetailsPageLayoutUtils = require(script.Parent.DetailsPageLayoutUtils)

local FFlagDetailsPageLayoutUseMeasuredSizeForInitialScroll = require(AppBlox.Flags.FFlagDetailsPageLayoutUseMeasuredSizeForInitialScroll)

local selection = { Selectable = false }
local binding = React.createBinding(0)

local function DetailsPageLayoutContent(props, ref)
	local detailsPageLayout = React.useContext(DetailsPageLayoutContext)

	local contentTopOffset = detailsPageLayout.contentTopOffset
	local hasFullBleed = detailsPageLayout.hasFullBleed
	local isFullscreen = detailsPageLayout.isFullscreen
	local isFullscreenOverlay = detailsPageLayout.isFullscreenOverlay
	local headerBarHeight = detailsPageLayout.headerBarHeight
	local hasHeader = detailsPageLayout.hasHeader
	local onCanvasPositionChanged = detailsPageLayout.onCanvasPositionChanged
	local fullBleedOverlapOffset = detailsPageLayout.fullBleedOverlapOffset
	local initialScrollY = detailsPageLayout.initialScrollY
	local hasValidContainerSize = detailsPageLayout.hasValidContainerSize
	local containerHeight = detailsPageLayout.containerHeight
	local onCanvasSizeChanged = detailsPageLayout.onCanvasSizeChanged
	local hasActions = detailsPageLayout.hasActions
	local actionBarHeight = detailsPageLayout.actionBarHeight
	local testId = detailsPageLayout.testId
	local gradientTopBleedOffset = detailsPageLayout.gradientTopBleedOffset
	local gradientMidTransparency = detailsPageLayout.gradientMidTransparency
	assert(testId, "DetailsPageLayout.Content must be used within DetailsPageLayout.Root")

	local callback = React.useCallback(
		function(scrollingFrame)
			if
				scrollingFrame
				and (FFlagDetailsPageLayoutUseMeasuredSizeForInitialScroll and hasFullBleed or initialScrollY > 0)
			then
				scrollingFrame.CanvasPosition = Vector2.new(0, initialScrollY)
			end
		end,
		{
			initialScrollY,
			if FFlagDetailsPageLayoutUseMeasuredSizeForInitialScroll then hasFullBleed else nil,
		}
	)

	local scrollingFrameRef = ReactUtils.useComposedRef(props.scrollingFrameRef, callback)

	local state, setState = React.useBinding(initialScrollY)
	local state2, setState2 = React.useBinding(0)

	local onCanvasPositionChanged2 = React.useCallback(function(scrollingFrame)
		setState(scrollingFrame.CanvasPosition.Y)
		if onCanvasPositionChanged then
			onCanvasPositionChanged(scrollingFrame)
		end
	end, { onCanvasPositionChanged })

	local size = React.useMemo(function()
		if not hasHeader or not hasActions or not actionBarHeight then
			return nil
		end
		return React.joinBindings({ hasHeader, hasActions, actionBarHeight }):map(function(list): UDim2
			local item = list[1]
			local item2 = list[2]
			local item3 = list[3]
			local headerBarHeight2 = if item then headerBarHeight else 0
			local item4 = if item2 then item3 else 0
			return UDim2.new(1, 0, 1, -(headerBarHeight2 + item4))
		end)
	end, { hasHeader, hasActions, actionBarHeight, headerBarHeight })

	local position = React.useMemo(function()
		if not hasHeader then
			return nil
		end
		return hasHeader:map(function(flag: boolean)
			return UDim2.new(0, 0, 0, if flag then headerBarHeight else 0)
		end)
	end, { hasHeader, headerBarHeight })

	local paddingTop = React.useMemo(
		function()
			if not contentTopOffset then
				return nil
			end
			return React.joinBindings({ contentTopOffset, containerHeight or binding }):map(function(list): UDim
				local item = list[1]
				local item2 = list[2]
				local offset = DetailsPageLayoutUtils.computeCanvasPaddingTop(
					item,
					hasFullBleed,
					fullBleedOverlapOffset,
					headerBarHeight
				)
				if item2 > 0 then
					offset = math.min(offset, item2 * 0.75)
				end
				return UDim.new(0, offset)
			end)
		end,
		{
			contentTopOffset,
			containerHeight,
			hasFullBleed,
			fullBleedOverlapOffset,
			headerBarHeight,
		}
	)

	local paddingBottom = React.useMemo(function()
		if not hasActions or not actionBarHeight then
			return nil
		end
		return React.joinBindings({ hasActions, actionBarHeight }):map(function(offsets): UDim
			local offset = offsets[1]
			local offset2 = offsets[2]
			return if offset then UDim.new(0, offset2) else UDim.new(0, 0)
		end)
	end, { hasActions, actionBarHeight })

	local position2 = React.useMemo(function()
		if not paddingTop then
			return nil
		end
		return React.joinBindings({ paddingTop, state }):map(function(list): UDim2
			local item = list[1]
			local item2 = list[2]
			return UDim2.new(0, 0, 0, item.Offset - item2 - gradientTopBleedOffset)
		end)
	end, { paddingTop, state, gradientTopBleedOffset })

	local size2 = React.useMemo(function()
		if not containerHeight then
			return nil
		end
		return React.joinBindings({ state2, containerHeight }):map(function(list): UDim2
			local item = list[1]
			local item2 = list[2]

			local v = if item > 0 then item else math.max(item2, 1)
			return UDim2.new(1, 0, 0, v + gradientTopBleedOffset)
		end)
	end, { state2, containerHeight, gradientTopBleedOffset })

	if isFullscreen then
		assert(size and position, "bindings required in fullscreen mode")

		return React.createElement(View, {
			Size = size,
			Position = position,
			ZIndex = 1,
			tag = "col bg-surface-0",
			testId = `{testId}--content`,
			ref = ref,
		}, {
			Children = React.createElement(React.Fragment, nil, props.children),
		})
	end

	assert(
		paddingTop and onCanvasPositionChanged and containerHeight and hasActions and actionBarHeight,
		"DetailsPageLayout.Content requires bindings in scroll mode"
	)

	if hasFullBleed and not hasValidContainerSize then
		return React.createElement(View, {
			tag = "size-full clip bg-surface-0",
			ZIndex = 1,
			testId = `{testId}--content`,
			ref = ref,
		})
	end

	local backgroundLayers = React.createElement(View, {
		Position = position2,
		Size = size2,
		tag = "col",
		ZIndex = 0,
	}, {
		GradientBar = if hasFullBleed and contentTopOffset
			then React.createElement(View, {
				Size = contentTopOffset:map(function(value: number)
					return UDim2.new(1, 0, 0, math.min(value, fullBleedOverlapOffset) + gradientTopBleedOffset)
				end),
				tag = "bg-surface-0",
				LayoutOrder = 0,
			}, {
				Gradient = React.createElement("UIGradient", {
					Rotation = 270,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(
							0.5,
							FFlagLuaAppEdpDirectionalGradientMidTransparency and gradientMidTransparency or 0.25
						),

						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			})
			else nil,

		SolidFill = React.createElement(View, {
			tag = "fill size-full-0 bg-surface-0",
			LayoutOrder = 1,
		}),
	})

	return React.createElement(View, {
		tag = "size-full clip",
		ZIndex = 1,
		ref = ref,
		testId = `{testId}--content`,
	}, {
		BackgroundLayers = backgroundLayers,
		ScrollContent = React.createElement(
			ScrollView,
			{
				scrollingFrameRef = scrollingFrameRef,
				selection = selection,
				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.new(1, 0, 0, 0),
					ScrollingDirection = Enum.ScrollingDirection.Y,
					ScrollingEnabled = if FFlagLuaAppMediaGalleryGamepadSupport
						then not isFullscreenOverlay and detailsPageLayout.disableFocusNavEngineScroll ~= true
						else not isFullscreenOverlay,
				},
				onAbsoluteCanvasSizeChanged = function(scrollingFrame)
					setState2(scrollingFrame.AbsoluteCanvasSize.Y)
					if onCanvasSizeChanged then
						local dy = scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteSize.Y
						onCanvasSizeChanged(dy)
					end
				end,
				onCanvasPositionChanged = onCanvasPositionChanged2,
				tag = "size-full clip",
				ZIndex = 1,
			},
			React.createElement(
				View,
				{ tag = "col size-full-0 auto-y" },
				{
					CanvasPadding = React.createElement("UIPadding", {
						PaddingTop = paddingTop,
						PaddingBottom = paddingBottom,
					}),

					ContentSection = React.createElement(View, {
						Size = containerHeight:map(function(yOffset: number)
							return UDim2.new(1, 0, 0, yOffset)
						end),
						tag = "auto-y",
						LayoutOrder = 1,
					}, {
						ContentBackground = React.createElement(
							View,
							{ tag = "col align-x-center size-full-0 auto-y" },
							{
								Children = React.createElement(React.Fragment, nil, props.children),
							}
						),
					}),
				}
			)
		),
	})
end

return React.memo(React.forwardRef(DetailsPageLayoutContent))