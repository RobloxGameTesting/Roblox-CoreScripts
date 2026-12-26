local GamepadService = game:GetService("GamepadService")

local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local useAnimatedBinding = ReactOtter.useAnimatedBinding
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local ScrollingFrameWithIndicators = require(AvatarExperienceUIKit.ScrollingFrameWithIndicators.ScrollingFrameWithIndicators)
local makeOtterSpringValue = require(AvatarExperienceUIKit.Utils.makeOtterSpringValue)
local getCenterScrollOffset = require(AvatarExperienceUIKit.Utils.getCenterScrollOffset)
local getRevealScrollOffset = require(AvatarExperienceUIKit.Utils.getRevealScrollOffset)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCategoryMenuVisualFixes = AvatarExperienceFlags.FFlagAXCategoryMenuVisualFixes
local FFlagAXScrollHighlightedTabIntoView = AvatarExperienceFlags.FFlagAXScrollHighlightedTabIntoView
local FFlagAXTabGroupScrollOnlyWhenClipped = AvatarExperienceFlags.FFlagAXTabGroupScrollOnlyWhenClipped
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local backgroundStyle = { Transparency = 1 }

local TabGroupTab = require(script.Parent.TabGroupTab)

local layout = {
	FillDirection = Enum.FillDirection.Horizontal,
	SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalFlex = Enum.UIFlexAlignment.None,
}
local backgroundStyle2 = { Transparency = 1 }

local options = {
	dampingRatio = 1,
	frequency = 5,
}

local function getActiveTabPosition(xOffset: number): UDim2
	return UDim2.new(0, xOffset, 1, 0)
end

local function getActiveTabSize(xOffset: number): UDim2
	return UDim2.new(0, xOffset, 0, 3)
end

local function TabGroup(props, ref)
	local tokens = useTokens()
	local animatedBinding, fn = useAnimatedBinding(0)
	local animatedBinding2, fn2 = useAnimatedBinding(0)

	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)
	local ref5
	if FFlagAXTabGroupScrollOnlyWhenClipped then
		ref5 = React.useRef(nil)
	end

	local callback = React.useCallback(function(p: number, p2: number, flag: boolean?)
		local flag2 = not flag and (not FFlagAXCategoryMenuVisualFixes or animatedBinding2:getValue() > 0)
		if flag2 then
			fn(makeOtterSpringValue(p, options))
			fn2(makeOtterSpringValue(p2, options))
		else
			fn(ReactOtter.instant(p))
			fn2(ReactOtter.instant(p2))
		end
	end, {})

	local callback2 = React.useCallback(function()
		local current = ref4.current
		local refCurrent = ref2.current
		local current2 = ref3.current
		if not current or not refCurrent or not current2 then
			return
		end

		local scrollingFrame = current.getScrollingFrame()
		if not scrollingFrame then
			return
		end

		local x
		if FFlagAXTabGroupScrollOnlyWhenClipped then
			x = scrollingFrame.AbsoluteWindowSize.X
		else
			x = scrollingFrame.AbsoluteSize.X
		end
		if x <= 0 then
			return
		end

		local x2 = scrollingFrame.CanvasPosition.X

		local v
		if FFlagAXTabGroupScrollOnlyWhenClipped then
			v = current2.AbsolutePosition.X - scrollingFrame.AbsolutePosition.X + x2
		else
			v = current2.AbsolutePosition.X - refCurrent.AbsolutePosition.X
		end
		if FFlagAXTabGroupScrollOnlyWhenClipped and ref5 then
			local x3 = current2.AbsoluteSize.X
			local x4 = scrollingFrame.AbsoluteCanvasSize.X
			local obscuredEdgeInset = current.getObscuredEdgeInset()

			local revealScrollOffset = getRevealScrollOffset(v, x3, x2, x, x4, obscuredEdgeInset)
			if revealScrollOffset ~= nil then
				ref5.current = revealScrollOffset
				current.scrollToOffset(revealScrollOffset)
				return
			end

			local scrollTarget = current.getScrollTarget()
			if scrollTarget ~= nil and scrollTarget == ref5.current and getRevealScrollOffset(
				v,
				x3,
				scrollTarget,
				x,
				x4,
				obscuredEdgeInset
			) ~= nil then
				current.setOffset(x2)
			end

			return
		end

		local x3 = v + current2.AbsoluteSize.X

		if x2 > v then
			current.scrollToOffset(v)
		elseif x3 > x2 + x then
			current.scrollToOffset(x3 - x)
		end
	end, {})

	local callback3
	if FFlagAXScrollHighlightedTabIntoView then
		callback3 = React.useCallback(function(instance)
			local current = ref4.current
			if not current then
				return
			end

			local scrollingFrame = current.getScrollingFrame()
			if not scrollingFrame then
				return
			end

			if not instance or not instance:IsDescendantOf(game) or not instance:IsDescendantOf(scrollingFrame) then
				return
			end

			local x = scrollingFrame.AbsoluteWindowSize.X
			local x2 = scrollingFrame.CanvasPosition.X
			local x3 = instance.AbsolutePosition.X - scrollingFrame.AbsolutePosition.X + x2

			local centerScrollOffset = getCenterScrollOffset(x3, instance.AbsoluteSize.X, x2, x)
			if centerScrollOffset == nil then
				return
			end

			current.scrollToOffset(centerScrollOffset)
		end, {})
	end

	local callback4 = React.useCallback(
		function(current)
			local refCurrent = ref2.current
			ref3.current = current

			for _, item in props.items do
				if item.id == props.activeTabId and item.ref then
					item.ref.current = current
				end
			end

			if current and refCurrent then
				local dx = current.AbsolutePosition.X - refCurrent.AbsolutePosition.X
				local x = current.AbsoluteSize.X
				callback(dx, x)

				if FFlagAXScrollHighlightedTabIntoView and not FFlagAXTabGroupScrollOnlyWhenClipped and callback3 then
					callback3(current)
				else
					callback2()
				end
			end
		end,
		{
			props.activeTabId,
			props.items,
			callback2,
			callback3,
			callback,
		}
	)

	React.useEffect(function()
		local current = ref2.current
		local refCurrent = ref3.current
		if refCurrent and current then
			local dx = refCurrent.AbsolutePosition.X - current.AbsolutePosition.X
			local x = refCurrent.AbsoluteSize.X

			callback(dx, x, FFlagAXCategoryMenuVisualFixes)

			if FFlagAXScrollHighlightedTabIntoView and not FFlagAXTabGroupScrollOnlyWhenClipped and callback3 then
				callback3(refCurrent)
			else
				callback2()
			end
		end
	end, { callback2, callback3, callback })

	if FFlagAXScrollHighlightedTabIntoView then
		React.useEffect(function()
			local current = ref4.current
			if not current then
				return
			end

			local scrollingFrame = current.getScrollingFrame()
			if not scrollingFrame then
				return
			end

			local selectionChangedConnection = scrollingFrame.SelectionChanged:Connect(
				function(_: boolean, _, p)
					if GamepadService.GamepadCursorEnabled then
						return
					end
					if callback3 then
						callback3(p)
					end
				end
			)

			return function()
				selectionChangedConnection:Disconnect()
			end
		end, {})
	end

	if FFlagAXCategoryMenuVisualFixes then
		React.useEffect(function()
			local found = false
			if props.activeTabId ~= nil then
				for _, item in props.items do
					if item.id == props.activeTabId then
						found = true
						break
					end
				end
			end
			if not found then
				ref3.current = nil
				fn(ReactOtter.instant(0))
				fn2(ReactOtter.instant(0))
			end
		end, { props.activeTabId, props.items })

		React.useImperativeHandle(props.controllerRef, function()
			return {
				scrollToOffset = function(p: number)
					local current = ref4.current
					if current then
						current.scrollToOffset(p)
					end
				end,
				setOffset = function(offset: number)
					local current = ref4.current
					if current then
						current.setOffset(offset)
					end
				end,
				getScrollingFrame = function()
					local current = ref4.current
					return if current then current.getScrollingFrame() else nil
				end,
				getScrollTarget = function()
					local current = ref4.current
					return if current then current.getScrollTarget() else nil
				end,
				getObscuredEdgeInset = function()
					local current = ref4.current
					return if current then current.getObscuredEdgeInset() else 0
				end,
			}
		end, {})
	end

	local children = {}
	for layoutOrder, item in props.items do
		local isActive = props.activeTabId == item.id
		children[item.id] = React.createElement(TabGroupTab, {
			ref = if isActive then callback4 else item.ref,
			text = item.text,
			onActivated = if props.onTabActivated
				then function()
					props.onTabActivated(item.id)
				end
				else nil,

			isActive = isActive,
			fontStyle = props.tabFontStyle,
			padding = props.tabPadding,
			textStyle = props.tabTextStyle,
			activeTextStyle = props.tabActiveTextStyle,
			LayoutOrder = layoutOrder,
			testId = if FFlagLuaAppAddTestIdsForArrow then item.testId else nil,
		})
	end

	local position = React.useMemo(function()
		return animatedBinding:map(getActiveTabPosition)
	end, {})

	local size = React.useMemo(function()
		return animatedBinding2:map(getActiveTabSize)
	end, {})

	local innerNavigation = React.createElement(View, {
		ref = ref2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		backgroundStyle = backgroundStyle2,
		layout = layout,
		ZIndex = -1,
	}, children)

	local activeTabIndicator = React.createElement("Frame", {
		Position = position,
		Size = size,
		BackgroundColor3 = tokens.Color.Content.Emphasis.Color3,
		AnchorPoint = Vector2.new(0, 1),
		BorderSizePixel = 0,
	})

	return React.createElement(
		ScrollingFrameWithIndicators,
		{
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = props.BackgroundTransparency,
			BackgroundColor3 = props.BackgroundColor3,
			LayoutOrder = props.LayoutOrder,
			Position = props.Position,
			ZIndex = props.ZIndex,
			ref = ref,
			controllerRef = ref4,
		},
		if FFlagAXCategoryMenuVisualFixes then {
			Content = React.createElement(View, {
				Size = UDim2.fromScale(0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				backgroundStyle = backgroundStyle,
			}, {
				InnerNavigation = innerNavigation,
				ActiveTabIndicator = activeTabIndicator,
			}),
		} else {
			InnerNavigation = innerNavigation,
			ActiveTabIndicator = activeTabIndicator,
		}
	)
end

return React.forwardRef(TabGroup)