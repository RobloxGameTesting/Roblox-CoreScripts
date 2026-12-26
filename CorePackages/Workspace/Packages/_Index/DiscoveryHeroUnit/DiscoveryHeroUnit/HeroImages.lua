local DiscoveryHeroUnit = script:FindFirstAncestor("DiscoveryHeroUnit")

local parent = DiscoveryHeroUnit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ArgCheck = require(parent.ArgCheck)

local FFlagLuaAppHomePageFirstImageLoadObserver = require(parent.SharedFlags).FFlagLuaAppHomePageFirstImageLoadObserver

local ParallaxUtils = require(DiscoveryHeroUnit.ParallaxUtils)
local useNormalizedVerticalProgress = ParallaxUtils.useNormalizedVerticalProgress
local getYPositionOffsetForMotion = ParallaxUtils.getYPositionOffsetForMotion
local getNormalizedTopPosition = ParallaxUtils.getNormalizedTopPosition
local HeroUnitTypes = require(DiscoveryHeroUnit.HeroUnitTypes)

local function calculateModifiedNormalizedPosition(
	normalizedPosition: number,
	current: number?,
	normalizedHeroUnitHeight: number?
): number -- 2 equivalent calls inferred from this helper
	if normalizedPosition < 0 and normalizedHeroUnitHeight and normalizedHeroUnitHeight > 0 then
		return math.clamp(normalizedPosition / normalizedHeroUnitHeight, -1, 0)
	end

	if current == nil or current <= 0 or current >= 1 then
		return normalizedPosition
	end

	return math.clamp(normalizedPosition / current, 0, 1)
end

local function computeNormalizedHeroUnitHeight(current, y: number) -- 2 equivalent calls inferred from this helper
	if current == nil then
		return nil
	end
	local y2 = current.AbsoluteWindowSize.Y
	if y2 <= 0 then
		return nil
	end
	return y / y2
end

local function HeroImages(props)
	ArgCheck.assert(props.foregroundAspectRatio > 0, "HeroImages: foregroundAspectRatio must be > 0")

	local ref = React.useRef(nil)

	local ref2 = React.useRef(nil)
	local frameSize, setFrameSize = React.useBinding(Vector2.new(0, 0))

	React.useEffect(function()
		if ref and ref.current then
			setFrameSize(ref.current.AbsoluteSize)
		end
	end, {})

	local callback = React.useCallback(function(guiObject)
		if guiObject then
			ref2.current = getNormalizedTopPosition(props.verticalScrollingFrameRef.current, guiObject)
			setFrameSize(guiObject.AbsoluteSize)
		end
	end, { props.verticalScrollingFrameRef })

	local normalizedPosition = useNormalizedVerticalProgress(props.verticalScrollingFrameRef, ref)

	local imageSize, setImageSize = React.useBinding(Vector2.new(0, 0))
	local callback2 = React.useCallback(
		function(p: number, p2: number, p3: number, p4: number, p5: number): Vector2
			ArgCheck.assert(p4 > 0)
			ArgCheck.assert(p5 > 0)

			local y = p - p2 + p3 * 2
			local x = p4 / p5 * y
			return Vector2.new(x, y)
		end,
		{}
	)

	local v = if props.foregroundAspectRatio == 1
		then props.foregroundOverflow + props.tokens.Padding.Small
		else props.foregroundOverflow - props.tokens.Padding.Small

	local v2 = props.backgroundOverflow * 2
	local backgroundOverflow = props.backgroundOverflow

	local yOffset = -props.foregroundOverflow
		* (if props.gradientHeightPercent and props.gradientHeightPercent > 0 then props.gradientHeightPercent else 1)
		+ (props.gradientHeightPercent >= 0.9 and 1 or 0)

	return React.createElement("Frame", {
		[React.Change.AbsoluteSize] = callback,
		ref = ref,
		BackgroundTransparency = 1,
		Size = props.Size,
		ZIndex = props.ZIndex,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		ClipsDescendants = true,
	}, {
		BackgroundImage = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.new(1, 0, 1, -props.foregroundOverflow),
			Position = UDim2.new(0.5, 0, 1, 0),
			BackgroundTransparency = 0,
			BackgroundColor3 = props.tokens.Color.Surface.Surface_100.Color3,
			ZIndex = 0,
			Image = props.backgroundImage,
			ScaleType = Enum.ScaleType.Crop,
			[React.Tag] = FFlagLuaAppHomePageFirstImageLoadObserver
				and "observed-image data-testid=--hero-unit-background-image"
				or "data-testid=--hero-unit-background-image",

			ImageRectOffset = if props.enableBackgroundAnimation
				then React.joinBindings({
					normalizedPosition = normalizedPosition,
					imageSize = imageSize,
					frameSize = frameSize,
				}):map(function(data): Vector2
					if ref2.current == nil then
						ref2.current = getNormalizedTopPosition(props.verticalScrollingFrameRef.current, ref.current)
					end

					local normalizedHeroUnitHeight = computeNormalizedHeroUnitHeight( -- inferred equivalent call
						props.verticalScrollingFrameRef.current,
						data.frameSize.Y
					)

					local modifiedNormalizedPosition = calculateModifiedNormalizedPosition( -- inferred equivalent call
						data.normalizedPosition,
						ref2.current,
						normalizedHeroUnitHeight
					)

					local yPositionOffset = getYPositionOffsetForMotion(
						modifiedNormalizedPosition,
						0,
						v2,
						backgroundOverflow
					)
					local imageSize = data.imageSize
					if imageSize.X > 0 and imageSize.Y > 0 and ref and ref.current then
						local frameSize = data.frameSize
						local vector = callback2(
							frameSize.Y,
							props.foregroundOverflow,
							props.backgroundOverflow,
							imageSize.X,
							imageSize.Y
						)

						return Vector2.new(
							(1 - frameSize.X / vector.X) * imageSize.X * 0.5,
							yPositionOffset * (imageSize.Y / vector.Y)
						)
					end
					return Vector2.new(0, 0)
				end)
				else nil,

			ImageRectSize = if props.enableBackgroundAnimation
				then React.joinBindings({
					imageSize = imageSize,
					frameSize = frameSize,
				}):map(function(value): Vector2
					local imageSize = value.imageSize
					if imageSize.X > 0 and imageSize.Y > 0 and ref and ref.current then
						local frameSize = value.frameSize
						local vector = callback2(
							frameSize.Y,
							props.foregroundOverflow,
							props.backgroundOverflow,
							imageSize.X,
							imageSize.Y
						)

						local x = frameSize.X / vector.X * imageSize.X
						local y = imageSize.Y - props.backgroundOverflow * 2 / vector.Y * imageSize.Y
						return Vector2.new(x, y)
					end
					return Vector2.new(0, 0)
				end)
				else nil,

			[React.Change.ContentImageSize] = function(p)
				if p then
					setImageSize(p.ContentImageSize)
				end
			end,
		}, {
			CornerRadius = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, props.cornerRadius),
			}),
		}),

		ForegroundImage = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			Size = UDim2.new(
				1,
				-props.foregroundOverflow,
				1 / props.foregroundAspectRatio,
				-props.foregroundOverflow / props.foregroundAspectRatio
			),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			Position = if props.enableForegroundAnimation
				then React.joinBindings({
					normalizedPosition = normalizedPosition,
					frameSize = frameSize,
				}):map(function(value): UDim2
					if ref2.current == nil then
						ref2.current = getNormalizedTopPosition(props.verticalScrollingFrameRef.current, ref.current)
					end

					local normalizedHeroUnitHeight = computeNormalizedHeroUnitHeight( -- inferred equivalent call
						props.verticalScrollingFrameRef.current,
						value.frameSize.Y
					)

					local modifiedNormalizedPosition = calculateModifiedNormalizedPosition( -- inferred equivalent call
						value.normalizedPosition,
						ref2.current,
						normalizedHeroUnitHeight
					)

					local y = value.frameSize.Y
					local difference = y - props.foregroundOverflow
					local ratio = difference / props.foregroundAspectRatio
					local v3 = -(ratio - y)

					if props.foregroundAspectRatio == 1 then
						v3 -= props.tokens.Size.Size_1500
					end

					local yPositionOffset = getYPositionOffsetForMotion(
						modifiedNormalizedPosition,
						v3,
						v,
						0
					)

					return UDim2.new(0.5, 0, 0, yPositionOffset)
				end)
				else UDim2.new(0.5, 0, 0, 0),
			Image = props.foregroundImage,
			ZIndex = 1,
			BackgroundTransparency = 1,
			[React.Tag] = FFlagLuaAppHomePageFirstImageLoadObserver
				and "observed-image data-testid=--hero-unit-foreground-image"
				or "data-testid=--hero-unit-foreground-image",
		}),

		HeroGradientFrame = props.gradient and React.createElement("Frame", {
			ZIndex = 2,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 1),
			Size = UDim2.new(props.gradientWidthPercent, 0, props.gradientHeightPercent, yOffset),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
		}, {
			HeroGradient = React.createElement("UIGradient", {
				Rotation = props.gradient.degree,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, props.gradient.startOpacity),
					NumberSequenceKeypoint.new(1, props.gradient.endOpacity),
				}),
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, props.gradient.startColor),
					ColorSequenceKeypoint.new(1, props.gradient.endColor),
				}),
			}),
			CornerRadius = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, props.cornerRadius),
			}),
		}) or nil,
	})
end

return React.memo(HeroImages)