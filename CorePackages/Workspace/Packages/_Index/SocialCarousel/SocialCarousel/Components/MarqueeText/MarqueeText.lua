local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local useTokens = Foundation.Hooks.useTokens
local usePreferences = Foundation.Hooks.usePreferences
local View = Foundation.View
local Text = Foundation.Text

local MarqueeTextMotion = require(script.Parent.MarqueeTextMotion)
local Enums = require(SocialCarousel.Common.Enums)
local MarqueePlayStatus = Enums.MarqueePlayStatus

local function renderCopy(text: string, fontStyle, xOffset: number, xOffset2: number)
	return React.createElement(Text, {
		Text = text,
		fontStyle = fontStyle,
		TextTruncate = Enum.TextTruncate.None,
		Size = UDim2.fromOffset(xOffset2, 0),
		Position = UDim2.fromOffset(xOffset, 0),
		tag = "auto-y text-align-x-left content-default",
	})
end

local function MarqueeText(props)
	local tokens = useTokens()
	local preferences = usePreferences()
	local fontStyle = props.fontStyle or tokens.Typography.LabelSmall
	local speed = if props.speed ~= nil then props.speed else MarqueeTextMotion.DEFAULT_SPEED
	local loops = if props.maxLoops ~= nil then props.maxLoops else MarqueeTextMotion.DEFAULT_MAX_LOOPS
	local playStatus = props.playStatus or MarqueePlayStatus.Playing
	local reducedMotion = if props.reducedMotion ~= nil then props.reducedMotion else preferences.reducedMotion
	local direction = props.direction
		or MarqueeTextMotion.textDirectionFromLocale(game:GetService("LocalizationService").RobloxLocaleId)
	local heartbeat = props.heartbeat or game:GetService("RunService").Heartbeat

	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(0)
	local state3, setState3 = React.useState(false)

	local ref = React.useRef(if props.initialOffset ~= nil then props.initialOffset else 0)

	local state4, setState4 = React.useBinding(ref.current)

	local ref2 = React.useRef(0)

	local ref3 = React.useRef(false)
	local ref4 = React.useRef(props.saveOffset)
	ref4.current = props.saveOffset

	local travelDistance = MarqueeTextMotion.travelDistance(state, state2)
	local overflows = MarqueeTextMotion.overflows(state, state2)
	local v = playStatus ~= MarqueePlayStatus.Idle
		and not reducedMotion
		and not state3
		and travelDistance > 0
		and (overflows or props.marqueeShortTitlesEnabled == true)

	local v2 = props.holdForNextLoop == true
		and state3
		and playStatus ~= MarqueePlayStatus.Idle
		and not reducedMotion
		and travelDistance > 0
		and (overflows or props.marqueeShortTitlesEnabled == true)

	local isPlaying = v and playStatus == MarqueePlayStatus.Playing
	local v3 = v or v2
	local sizefull0autoytextalignxcentertexttruncateendcontentdefault = not v3 and overflows

	React.useEffect(function()
		local current = ref.current
		ref.current = 0
		ref2.current = 0
		ref3.current = false
		setState4(current)
		setState3(false)
		local refCurrent = ref4.current
		if refCurrent ~= nil then
			refCurrent(current)
		end
	end, { props.text, loops, reducedMotion, props.runId, ref4 })

	local callback = React.useCallback(function(p: number)
		if not isPlaying then
			return
		end

		local result = MarqueeTextMotion.advance({
			offset = state4:getValue(),
			loopsCompleted = ref2.current,
			finished = false,
		}, travelDistance, speed, p, loops)

		ref2.current = result.loopsCompleted

		if result.finished then
			if ref3.current then
				return
			end
			ref3.current = true
			setState4(0)
			setState3(true)
			if props.onFinished then
				props.onFinished()
			end
		else
			setState4(result.offset)
			local current = ref4.current
			if current ~= nil then
				current(result.offset)
			end
		end
	end, { isPlaying, travelDistance, speed, loops, props.onFinished, state4, ref4 })

	React.useEffect(function()
		if not isPlaying then
			return function() end
		end

		local connection = heartbeat:Connect(callback)
		return function()
			connection:Disconnect()
		end
	end, { isPlaying, heartbeat, callback })

	React.useEffect(function()
		return function()
			if ref3.current then
				return
			end
			local current = ref4.current
			if current ~= nil then
				current(state4:getValue())
			end
		end
	end, { state4, ref4 })

	local isRightToLeft = direction == Enum.TextDirection.RightToLeft

	local position = state4:map(function(value: number): UDim2
		if not v3 then
			return UDim2.fromOffset(0, 0)
		end
		local xOffset = MarqueeTextMotion.signedOffset(value, direction)
		if isRightToLeft then
			return UDim2.new(1, xOffset, 0, 0)
		end
		return UDim2.fromOffset(xOffset, 0)
	end)

	local content

	if v3 then
		local xOffset = travelDistance + state
		content = React.createElement(View, {
			Size = UDim2.fromOffset(xOffset, 0),
			tag = "auto-y no-clip",
			AnchorPoint = if isRightToLeft then Vector2.new(1, 0) else Vector2.new(0, 0),
			Position = position,
		}, {
			Leading = renderCopy(props.text, fontStyle, if isRightToLeft then travelDistance else 0, state),
			Trailing = renderCopy(props.text, fontStyle, if isRightToLeft then 0 else travelDistance, state),
		})
	else
		content = React.createElement(Text, {
			Text = props.text,
			fontStyle = fontStyle,
			TextTruncate = if sizefull0autoytextalignxcentertexttruncateendcontentdefault
				then Enum.TextTruncate.AtEnd
				else Enum.TextTruncate.None,
			tag = {
				["size-full-0 auto-y text-align-x-center text-truncate-end content-default"] = sizefull0autoytextalignxcentertexttruncateendcontentdefault,
				["size-full-0 auto-y text-align-x-center content-default"] = not sizefull0autoytextalignxcentertexttruncateendcontentdefault,
			},
			testId = "marquee-text",
		})
	end

	return React.createElement(View, {
		tag = "size-full-0 auto-y clip",
		LayoutOrder = props.LayoutOrder,
		onAbsoluteSizeChanged = function(guiObject)
			setState2(guiObject.AbsoluteSize.X)
		end,
	}, {
		Measure = React.createElement(Text, {
			Text = props.text,
			fontStyle = fontStyle,
			TextTransparency = 1,
			TextTruncate = Enum.TextTruncate.None,
			tag = "size-0 auto-x",
			onAbsoluteSizeChanged = function(guiObject)
				setState(guiObject.AbsoluteSize.X)
			end,
		}),
		Content = content,
	})
end

return MarqueeText