local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local AppCommonLib = require(parent.AppCommonLib)

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local useIndicatorScrollAnimation = require(MediaGallery.Hooks.useIndicatorScrollAnimation)
local MediaGalleryConstants = require(MediaGallery.MediaGalleryConstants)
local MAX_VISIBLE_INDICATORS = MediaGalleryConstants.MAX_VISIBLE_INDICATORS

local FFlagLuaAppMediaGalleryPageIndicatorOpacity = require(parent.SharedFlags).FFlagLuaAppMediaGalleryPageIndicatorOpacity

local function getDotAnchorPointAtIndex(p: number, previousItemIndex: number, currentItemIndex: number): Vector2
	if previousItemIndex > currentItemIndex then
		if p == previousItemIndex then
			return Vector2.new(1, 0.5)
		elseif p == currentItemIndex then
			return Vector2.new(0, 0.5)
		end
	elseif previousItemIndex < currentItemIndex then
		if p == previousItemIndex then
			return Vector2.new(0, 0.5)
		elseif p == currentItemIndex then
			return Vector2.new(1, 0.5)
		end
	end

	return Vector2.new(0.5, 0.5)
end

local function getDotPositionAtIndex(p: number, previousItemIndex: number, currentItemIndex: number): UDim2
	if previousItemIndex > currentItemIndex then
		if p == previousItemIndex then
			return UDim2.fromScale(1, 0.5)
		elseif p == currentItemIndex then
			return UDim2.fromScale(0, 0.5)
		end
	elseif previousItemIndex < currentItemIndex then
		if p == previousItemIndex then
			return UDim2.fromScale(0, 0.5)
		elseif p == currentItemIndex then
			return UDim2.fromScale(1, 0.5)
		end
	end

	return UDim2.fromScale(0.5, 0.5)
end

local function MediaGalleryPageIndicators(props)
	local tokens = useTokens()

	local size_100 = tokens.Size.Size_100
	local size_150 = tokens.Size.Size_150
	local size_200 = tokens.Size.Size_200

	local size_ = if FFlagLuaAppMediaGalleryPageIndicatorOpacity then tokens.Size.Size_600 else tokens.Size.Size_800

	local indicatorPadding =
		if FFlagLuaAppMediaGalleryPageIndicatorOpacity then tokens.Size.Size_150 else tokens.Padding.Small

	local muted = tokens.DarkMode.Content.Muted
	local emphasis = tokens.DarkMode.Content.Emphasis
	local white = if FFlagLuaAppMediaGalleryPageIndicatorOpacity then tokens.Color.Extended.White else nil

	local indicatorScrollAnimation = useIndicatorScrollAnimation({
		numberOfItems = props.numberOfItems,
		startIndex = props.startIndex,
		scrolledSignal = props.mediaGalleryScrolledSignal,
		useSpring = props.useSpring,
		springConfig = props.springConfig,
		indicatorSize = size_200,
		indicatorPadding = indicatorPadding,
	})

	local min = math.min(props.numberOfItems, MAX_VISIBLE_INDICATORS)

	local xOffset = React.useMemo(function()
		return (min - 1) * (size_200 + indicatorPadding) + size_
	end, { min, size_200, indicatorPadding, size_ })

	local ref = React.useRef({})

	local callback = React.useCallback(
		function(p: number): UDim2
			local min2 = math.min(indicatorScrollAnimation.firstVisibleIndex + min - 1, props.numberOfItems)
			local flag = indicatorScrollAnimation.firstVisibleIndex > 1
			local flag2 = min2 < props.numberOfItems

			if p == indicatorScrollAnimation.currentItemIndex then
				return UDim2.fromOffset(size_, size_200)
			end

			if flag then
				if p < indicatorScrollAnimation.firstVisibleIndex then
					return UDim2.fromOffset(0, 0)
				elseif p == indicatorScrollAnimation.firstVisibleIndex then
					return UDim2.fromOffset(size_100, size_100)
				elseif p == indicatorScrollAnimation.firstVisibleIndex + 1 then
					return UDim2.fromOffset(size_150, size_150)
				end
			end

			if flag2 then
				if min2 < p then
					return UDim2.fromOffset(0, 0)
				elseif p == min2 then
					return UDim2.fromOffset(size_100, size_100)
				elseif p == min2 - 1 then
					return UDim2.fromOffset(size_150, size_150)
				end
			end

			return UDim2.fromOffset(size_200, size_200)
		end,
		{
			props.numberOfItems,
			min,
			indicatorScrollAnimation.firstVisibleIndex,
			indicatorScrollAnimation.currentItemIndex,
			size_100,
			size_150,
			size_200,
			size_,
		}
	)

	local children = React.useMemo(
		function()
			local children = {}

			for i = 1, props.numberOfItems do
				local entry = ref.current[i]
				local result = callback(i)

				local v
				if not FFlagLuaAppMediaGalleryPageIndicatorOpacity then
					v = muted
				elseif i ~= indicatorScrollAnimation.currentItemIndex then
					v = white.White_20
				elseif props.currentItemProgressBinding then
					v = muted
				else
					v = white.White_100
				end

				children["Indicator" .. i] = React.createElement("Frame", {
					Size = UDim2.fromOffset(
						if i == indicatorScrollAnimation.currentItemIndex then size_ else size_200,
						size_200
					),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = i,
				}, {
					Dot = React.createElement("Frame", {
						AnchorPoint = getDotAnchorPointAtIndex(
							i,
							indicatorScrollAnimation.previousItemIndex,
							indicatorScrollAnimation.currentItemIndex
						),
						Position = getDotPositionAtIndex(
							i,
							indicatorScrollAnimation.previousItemIndex,
							indicatorScrollAnimation.currentItemIndex
						),
						Size = indicatorScrollAnimation.animationProgressBinding:map(function(alpha: number)
							if entry == nil then
								return result
							end
							return entry:Lerp(result, alpha)
						end),

						BackgroundColor3 = v.Color3,
						BackgroundTransparency = v.Transparency,
						BorderSizePixel = 0,
					}, {
						UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),

						ProgressBar = if i == indicatorScrollAnimation.currentItemIndex and props.currentItemProgressBinding
							then React.createElement("Frame", {
								Size = props.currentItemProgressBinding:map(function(value: number)
									return UDim2.fromOffset(
										size_200 + value * (size_ - size_200),
										size_200
									)
								end),
								BackgroundColor3 = emphasis.Color3,
								BackgroundTransparency = emphasis.Transparency,
								BorderSizePixel = 0,
							}, {
								UICorner = React.createElement("UICorner", {
									CornerRadius = UDim.new(1, 0),
								}),
							})
							else nil,
					}),
				})
			end

			return children
		end,
		{
			props.numberOfItems,
			props.currentItemProgressBinding,
			indicatorScrollAnimation.previousItemIndex,
			indicatorScrollAnimation.currentItemIndex,
			callback,
			size_200,
			size_,
			muted,
			emphasis,
			indicatorScrollAnimation.animationProgressBinding,
			if FFlagLuaAppMediaGalleryPageIndicatorOpacity then white else nil,
		}
	)

	React.useEffect(function()
		for i = 1, props.numberOfItems do
			ref.current[i] = callback(i)
		end
	end, { props.numberOfItems, callback })

	return React.createElement("ScrollingFrame", {
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Size = UDim2.fromOffset(xOffset, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = props.ZIndex,
		ClipsDescendants = true,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollingEnabled = false,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.fromOffset(0, size_200),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasPosition = indicatorScrollAnimation.canvasPositionBinding,
		Selectable = false,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			Padding = UDim.new(0, indicatorPadding),
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Items = React.createElement(React.Fragment, {}, children),
	})
end

return React.memo(MediaGalleryPageIndicators)