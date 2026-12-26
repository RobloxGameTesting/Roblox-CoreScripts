local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local useAnimatedBinding = ReactOtter.useAnimatedBinding
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View
local IconButton = Foundation.IconButton
local InputSize = Foundation.Enums.InputSize
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant

local makeOtterSpringValue = require(AvatarExperienceUIKit.Utils.makeOtterSpringValue)
local shouldShowScrollArrowsForInputType = require(AvatarExperienceUIKit.Utils.shouldShowScrollArrowsForInputType)
local getFixedTabHeight = require(AvatarExperienceUIKit.Utils.getFixedTabHeight)
local gradientTransparency2 = require(script.Parent.gradientTransparency)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCategoryMenuVisualFixes = AvatarExperienceFlags.FFlagAXCategoryMenuVisualFixes
local FFlagAXCategoryTabFullRowTapArea = AvatarExperienceFlags.FFlagAXCategoryTabFullRowTapArea
local FFlagAXFixScrollingFrameGradientOverlap = AvatarExperienceFlags.FFlagAXFixScrollingFrameGradientOverlap
local FFlagAXTabGroupScrollOnlyWhenClipped = AvatarExperienceFlags.FFlagAXTabGroupScrollOnlyWhenClipped

local options = {
	dampingRatio = 1,
	frequency = 5,
}

local icon = {
	name = IconName.ChevronLargeLeft,
	variant = IconVariant.Filled,
}

local icon2 = {
	name = IconName.ChevronLargeRight,
	variant = IconVariant.Filled,
}

local function scrollingFrameCanScrollLeft(scrollingFrame): boolean -- 2 equivalent calls inferred from this helper
	return scrollingFrame.CanvasPosition.X > 0
end

local function scrollingFrameCanScrollRight(scrollingFrame): boolean -- 2 equivalent calls inferred from this helper
	return scrollingFrame.AbsoluteCanvasSize.X - scrollingFrame.CanvasPosition.X > scrollingFrame.AbsoluteSize.X
end

local function getCanvasPosition(x: number): Vector2
	return Vector2.new(x, 0)
end

local function gradientTransparency(list, value: number, backgroundTransparency: number): NumberSequence?
	local remaining = 1 - backgroundTransparency
	local product = remaining * list[1]
	local product2 = remaining * list[2]
	local item = list[3]
	if item < 1 then
		return nil
	end

	local time = if item < value then 1 else value / item
	local numberSequenceKeypoints = {}
	if product > 0 then
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(0, 1 - product))
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time, 1 - product))
		table.insert(
			numberSequenceKeypoints,
			NumberSequenceKeypoint.new(time + time * product, 1)
		)
	else
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(0, 1))
	end
	if product2 > 0 then
		table.insert(
			numberSequenceKeypoints,
			NumberSequenceKeypoint.new(1 - time * product2 - time, 1)
		)

		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(1 - time, 1 - product2))
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(1, 1 - product2))
	else
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(1, 1))
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

local function makeGradientTransparency(p: number, backgroundTransparency: number) -- 1 equivalent call inferred from this helper
	return function(list)
		if FFlagAXFixScrollingFrameGradientOverlap then
			return gradientTransparency2.fittedGradientTransparency(list, p, backgroundTransparency)
		end
		return gradientTransparency(list, p, backgroundTransparency)
	end
end

local function makeButtonTransparency(list)
	local item = list[1]
	local item2 = list[2]
	return 1 - item * item2
end

local function isVisibleFromTransparency(x: number): boolean
	return x < 1
end

local function ScrollingFrameWithIndicators(props, ref)
	local tokens = useTokens()

	local backgroundTransparency = props.BackgroundTransparency or tokens.Color.Common.NavigationBar.Transparency
	local backgroundColor3 = props.BackgroundColor3 or tokens.Color.Common.NavigationBar.Color3

	local size_ = if FFlagAXCategoryMenuVisualFixes then tokens.Size.Size_150 else tokens.Size.Size_100
	if FFlagAXCategoryTabFullRowTapArea then
		size_ = 0
	end
	local offset = if FFlagAXCategoryMenuVisualFixes then size_ * 2 else size_

	local v = tokens.Size.Size_300 * 2

	local animatedBinding, fn = useAnimatedBinding(0)
	local animatedBinding2, fn2 = useAnimatedBinding(0)
	local state, setState = React.useBinding(0)
	local animatedBinding3, fn3 = useAnimatedBinding(0)
	local state2, setState2 = React.useState(false)
	local result
	if FFlagAXCategoryMenuVisualFixes then
		local lastInput = Responsive.useLastInput()
		result = shouldShowScrollArrowsForInputType(lastInput)
	end

	local v2
	local callback
	if FFlagAXTabGroupScrollOnlyWhenClipped then
		local ref2 = React.useRef(nil)
		v2 = ref2
		callback = React.useCallback(function()
			ref2.current = nil
		end, {})
	end

	local animatedBinding4, fn4 = useAnimatedBinding(0, callback)
	local ref2 = React.useRef(nil)

	local canvasPosition = React.useMemo(function()
		return animatedBinding4:map(getCanvasPosition)
	end, {})

	local transparency = React.useMemo(
		function()
			return React.joinBindings({
				animatedBinding,
				animatedBinding2,
				state,
			}):map(makeGradientTransparency(v, backgroundTransparency)) -- inferred equivalent call
		end,
		if FFlagAXTabGroupScrollOnlyWhenClipped then { v, backgroundTransparency } else {
			tokens,
			backgroundTransparency,
		}
	)

	local groupTransparency = React.useMemo(function()
		return React.joinBindings({ animatedBinding2, animatedBinding3 }):map(makeButtonTransparency)
	end, {})

	local groupTransparency2 = React.useMemo(function()
		return React.joinBindings({ animatedBinding, animatedBinding3 }):map(makeButtonTransparency)
	end, {})

	local visible = React.useMemo(function()
		return groupTransparency2:map(isVisibleFromTransparency)
	end, {})

	local visible2 = React.useMemo(function()
		return groupTransparency:map(isVisibleFromTransparency)
	end, {})

	local onActivated = React.useCallback(function()
		local current = ref2.current
		if current then
			fn4(ReactOtter.instant(current.CanvasPosition.X))
			fn4(
				makeOtterSpringValue(
					current.AbsoluteCanvasSize.X - current.AbsoluteSize.X,
					options
				)
			)
			if FFlagAXTabGroupScrollOnlyWhenClipped and v2 then
				v2.current = current.AbsoluteCanvasSize.X - current.AbsoluteSize.X
			end
		end
	end, {})

	local onActivated2 = React.useCallback(function()
		local current = ref2.current
		if current then
			fn4(ReactOtter.instant(current.CanvasPosition.X))
			fn4(makeOtterSpringValue(0, options))
			if FFlagAXTabGroupScrollOnlyWhenClipped and v2 then
				v2.current = 0
			end
		end
	end, {})

	local function onMouseEnter()
		if FFlagAXCategoryMenuVisualFixes and not result then
			return
		end
		fn3(makeOtterSpringValue(1, options))
		setState2(true)
	end

	local function onMouseLeave()
		if FFlagAXCategoryMenuVisualFixes and not result then
			return
		end
		fn3(makeOtterSpringValue(0, options))
		setState2(false)
	end

	if FFlagAXCategoryMenuVisualFixes then
		React.useEffect(function()
			if not result then
				fn3(ReactOtter.instant(0))
				setState2(false)
			end
		end, { result })
	end

	local function onCanvasChanged(scrollingFrame)
		local v = if scrollingFrameCanScrollLeft(scrollingFrame) then 1 else 0 -- inferred equivalent call
		fn(makeOtterSpringValue(v, options))
		local v3 = if scrollingFrameCanScrollRight(scrollingFrame) then 1 else 0 -- inferred equivalent call
		fn2(makeOtterSpringValue(v3, options))
	end

	local function onSizeChanged(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end

	React.useEffect(function()
		local current = ref2.current
		if current then
			local v = if scrollingFrameCanScrollLeft(current) then 1 else 0 -- inferred equivalent call
			fn(ReactOtter.instant(v))
			local v3 = if scrollingFrameCanScrollRight(current) then 1 else 0 -- inferred equivalent call
			fn2(ReactOtter.instant(v3))
		end
	end, {})

	if FFlagAXCategoryMenuVisualFixes then
		local scrollToOffset = React.useCallback(function(current: number)
			local refCurrent = ref2.current
			if refCurrent then
				fn4(ReactOtter.instant(refCurrent.CanvasPosition.X))
				fn4(makeOtterSpringValue(current, options))
				if FFlagAXTabGroupScrollOnlyWhenClipped and v2 then
					v2.current = current
				end
			end
		end, {})

		local setOffset = React.useCallback(function(p: number)
			local current = ref2.current
			if current then
				fn4(ReactOtter.instant(p))
				if FFlagAXTabGroupScrollOnlyWhenClipped and v2 then
					v2.current = nil
				end
			end
		end, {})

		React.useImperativeHandle(
			props.controllerRef,
			function()
				return {
					scrollToOffset = scrollToOffset,
					setOffset = setOffset,
					getScrollingFrame = function()
						return ref2.current
					end,
					getScrollTarget = function()
						return if v2 then v2.current else nil
					end,
					getObscuredEdgeInset = function()
						return v * 2
					end,
				}
			end,
			if FFlagAXTabGroupScrollOnlyWhenClipped then { scrollToOffset, setOffset, v } else {
				scrollToOffset,
				setOffset,
			}
		)
	end

	local size_1000 = tokens.Size.Size_1000
	local fixedTabHeight = getFixedTabHeight(tokens)

	local yOffset = size_ + fixedTabHeight + offset

	return React.createElement("Frame", {
		Size = if FFlagAXCategoryMenuVisualFixes then UDim2.new(1, 0, 0, size_1000) else UDim2.fromScale(1, 0),
		AutomaticSize = if FFlagAXCategoryMenuVisualFixes then Enum.AutomaticSize.None else Enum.AutomaticSize.Y,

		ClipsDescendants = if FFlagAXCategoryMenuVisualFixes then false else nil,
		BackgroundTransparency = backgroundTransparency,
		BackgroundColor3 = backgroundColor3,
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex,
		Position = props.Position,
		BorderSizePixel = 0,
		ref = ref,
	}, {
		ScrollingFrame = React.createElement(
			"ScrollingFrame",
			{
				ClipsDescendants = true,
				Size = if FFlagAXCategoryMenuVisualFixes then UDim2.new(1, 0, 0, yOffset) else UDim2.fromScale(1, 0),

				Position = if FFlagAXCategoryMenuVisualFixes then UDim2.fromOffset(0, -size_) else nil,
				AutomaticSize = if FFlagAXCategoryMenuVisualFixes then Enum.AutomaticSize.None else Enum.AutomaticSize.Y,
				Selectable = false,
				CanvasSize = UDim2.fromScale(1, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.XY,
				ScrollBarThickness = 0,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ElasticBehavior =
					if FFlagAXCategoryMenuVisualFixes then Enum.ElasticBehavior.Never else Enum.ElasticBehavior.Always,
				ScrollingDirection = Enum.ScrollingDirection.X,
				CanvasPosition = canvasPosition,
				[React.Change.AbsoluteSize] = onSizeChanged,
				[React.Change.CanvasSize] = onCanvasChanged,
				[React.Change.AbsoluteCanvasSize] = onCanvasChanged,
				[React.Change.CanvasPosition] = onCanvasChanged,
				[React.Event.MouseEnter] = onMouseEnter,
				[React.Event.MouseLeave] = onMouseLeave,
				ref = ref2,
			},
			if FFlagAXCategoryMenuVisualFixes then {
				FocusCursorInset = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, size_),
					PaddingBottom = UDim.new(0, offset),
					PaddingLeft = UDim.new(0, size_),
					PaddingRight = UDim.new(0, size_),
				}),
				Content = React.createElement(React.Fragment, nil, props.children),
			} else React.createElement(React.Fragment, nil, props.children)
		),
		OverlayFrame = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
			BorderSizePixel = 0,
			BackgroundColor3 = backgroundColor3,
		}, {
			Gradient = React.createElement("UIGradient", { Transparency = transparency }),
			LeftButton = React.createElement(
				View,
				{
					Position = if FFlagAXCategoryMenuVisualFixes
						then UDim2.new(0, 0, 0, fixedTabHeight / 2)
						else UDim2.fromScale(0, 0.5),
					AnchorPoint = Vector2.new(0, 0.5),
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					GroupTransparency = groupTransparency2,
					Visible = visible,
				},
				React.createElement(IconButton, {
					isDisabled = not state2,
					size = InputSize.Small,
					icon = icon,
					onActivated = onActivated2,
				})
			),
			RightButton = React.createElement(
				View,
				{
					Position = if FFlagAXCategoryMenuVisualFixes
						then UDim2.new(1, 0, 0, fixedTabHeight / 2)
						else UDim2.fromScale(1, 0.5),
					AnchorPoint = Vector2.new(1, 0.5),
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					GroupTransparency = groupTransparency,
					Visible = visible2,
				},
				React.createElement(IconButton, {
					isDisabled = not state2,
					size = InputSize.Small,
					icon = icon2,
					onActivated = onActivated,
				})
			),
		}),
	})
end

return React.forwardRef(ScrollingFrameWithIndicators)