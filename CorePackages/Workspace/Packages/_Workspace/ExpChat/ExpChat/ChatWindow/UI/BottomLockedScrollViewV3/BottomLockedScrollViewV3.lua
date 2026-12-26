local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)

local Config = require(ExpChat.Config)
local advanceHistoryScroll = require(script.Parent.advanceHistoryScroll)

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local debounce = require(ExpChat.ChatWindow.Helpers.debounce)
local getFFlagExpChatSendWindowScrollEvent = require(ExpChat.Flags.getFFlagExpChatSendWindowScrollEvent)
local defineFastInt = game:DefineFastInt("ExpChatWindowScrollV3Debounce", 0)
local FFlagExpChatLimitScrollingV2Window = require(ExpChat.Flags.FFlagExpChatLimitScrollingV2Window)
local FFlagExpChatScrollbarInset = require(ExpChat.Flags.FFlagExpChatScrollbarInset)
local FFlagExpChatRenderHistoricalMessages = require(ExpChat.Flags.FFlagExpChatRenderHistoricalMessages)

local expChatPerfTracker = require(parent.ChatUIPrimitives).Telemetry.ExpChatPerfTracker
local fFlagExpChatPerfTrackerTabName = require(parent.ChatUIPrimitives).Flags.FFlagExpChatPerfTrackerTabName
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)

local v = game:DefineFastInt("ExpChatScrollLockThreshold", 90) / 100

local function isScrollbarNearBottom(scrollingFrame): boolean -- 1 equivalent call inferred from this helper
	local absoluteWindowSize = scrollingFrame.AbsoluteWindowSize
	local canvasPosition = scrollingFrame.CanvasPosition
	local absoluteCanvasSize = scrollingFrame.AbsoluteCanvasSize
	local difference = absoluteCanvasSize - absoluteWindowSize
	local ratio = canvasPosition.Y / difference.Y

	if absoluteCanvasSize.Y <= absoluteWindowSize.Y then
		return true
	end

	return ratio >= v
end

local function isMouseMovementOrTouch(preferredInput): boolean -- 2 equivalent calls inferred from this helper
	return preferredInput == Enum.PreferredInput.KeyboardAndMouse or preferredInput == Enum.PreferredInput.Touch
end

local fn = debounce(function()
	TextChatService:SendExpChatWindowScroll()
end, defineFastInt)

local function BottomLockedScrollViewV3(props)
	local style = useStyle()
	local theme = style.Theme

	local ref = React.useRef(nil)
	local scrollToTopOnReset = props.scrollToTopOnReset == true
	local ref2 = React.useRef(not scrollToTopOnReset)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(false)
	local ref5 = React.useRef(nil)
	local state, setState = React.useBinding(false)
	local ref6 = React.useRef(false)
	local ref7 = React.useRef({ canvasHeight = nil, historicalCount = 0 })

	local signalState = SignalsReact.useSignalState(props.messageComponentsSignal)

	local callback = React.useCallback(function()
		local preferredInput = UserInputService.PreferredInput
		if isMouseMovementOrTouch(preferredInput) then -- inferred equivalent call
			setState(true)
		end

		if preferredInput == Enum.PreferredInput.Touch then
			ref6.current = true
		end
	end, { UserInputService.PreferredInput })

	local callback2 = React.useCallback(function()
		local preferredInput = UserInputService.PreferredInput
		if isMouseMovementOrTouch(preferredInput) then -- inferred equivalent call
			setState(false)
		end

		if preferredInput == Enum.PreferredInput.Touch then
			ref6.current = false

			if ref5.current ~= nil and ref5.current == ref3.current and ref.current then
				ref.current.CanvasPosition = Vector2.new(0, 0)
				ref4.current = true
				ref5.current = nil
			end
		end
	end, { UserInputService.PreferredInput })

	local ref8 = React.useRef(nil)
	React.useEffect(function()
		return function()
			if ref8.current then
				ref8.current.cleanup()
			end
		end
	end, {})

	local ref9 = React.useRef(props.selectedChannelName)
	ref9.current = props.selectedChannelName

	local callback3 = React.useCallback(function(scrollingFrame)
		if ref8.current == nil then
			local current = ref9.current
			ref8.current = expChatPerfTracker.startChatWindowScrollInterval(
				expChatPerfTracker.Events.ChatWindowScrollInterval,
				scrollingFrame,
				{},
				if fFlagExpChatPerfTrackerTabName and current then { tabName = current } else nil
			)
		end
		if ref8.current then
			ref8.current.onScrollTick()
		end
		ref2.current = isScrollbarNearBottom(scrollingFrame) -- inferred equivalent call
		if getFFlagExpChatSendWindowScrollEvent() and not ref2.current then
			fn()
		end
		if props.onCanvasPositionChanged then
			local dy = math.max(scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteWindowSize.Y, 0)
			props.onCanvasPositionChanged(scrollingFrame.CanvasPosition, dy)
		end
	end, { props.onCanvasPositionChanged })

	local callback4 = React.useCallback(function(scrollingFrame)
		if ref2.current and not ref6.current then
			scrollingFrame.CanvasPosition = Vector2.new(0, 9007199254740992)
		end
	end, {})

	local scrollResetKey = props.scrollResetKey

	React.useEffect(function()
		if ref3.current ~= scrollResetKey then
			ref3.current = scrollResetKey
			ref4.current = false
			ref5.current = nil
		end

		local v = scrollResetKey and scrollToTopOnReset and not ref4.current

		local v2 = scrollResetKey and props.isChannelBarVisible and not scrollToTopOnReset and not ref4.current
		if v then
			ref2.current = false
			if not ref6.current and ref.current then
				ref.current.CanvasPosition = Vector2.new(0, 0)
				ref4.current = true
				ref5.current = nil
			else
				ref5.current = scrollResetKey
			end
		elseif v2 then
			ref2.current = true
			if not ref6.current and ref.current then
				ref.current.CanvasPosition = Vector2.new(0, 9007199254740992)
			end
		end
	end, { scrollResetKey, props.isChannelBarVisible, scrollToTopOnReset })

	React.useEffect(function()
		local current = ref.current
		if not current then
			return
		end

		local historicalMessageCountSignal = props.historicalMessageCountSignal

		local absoluteCanvasSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteCanvasSize")
			:Connect(function()
				if FFlagExpChatRenderHistoricalMessages and historicalMessageCountSignal then
					local y = advanceHistoryScroll(
						ref7.current,
						current.AbsoluteCanvasSize.Y,
						historicalMessageCountSignal(false)
					)
					if y > 0 and not ref2.current and not ref6.current then
						current.CanvasPosition += Vector2.new(0, y)
					end
				end

				if ref2.current and not ref6.current and ref.current then
					ref.current.CanvasPosition = Vector2.new(0, 9007199254740992)
				end
			end)

		return function()
			absoluteCanvasSizeChangedConnection:Disconnect()
		end
	end, {
		ref2.current,
		ref6.current,
		ref.current,
		scrollResetKey,
		props.historicalMessageCountSignal,
	})

	local paddingTop = if type(props.contentTopPadding) == "number"
		then UDim.new(0, props.contentTopPadding)
		elseif props.contentTopPadding ~= nil then props.contentTopPadding:map(
			function(offset: number)
				return UDim.new(0, offset)
			end
		)
		else nil

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = props.Size,
		[React.Event.InputBegan] = callback,
		[React.Event.InputEnded] = callback2,
	}, {
		padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 0),
			PaddingBottom = UDim.new(0, 0),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
		}),
		scrollView = React.createElement("ScrollingFrame", {
			ref = ref,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BorderSizePixel = 0,
			ScrollBarImageColor3 = theme.UIEmphasis.Color,
			ScrollBarImageTransparency = state:map(function(value)
				return if value then 0 else 1
			end),
			ScrollBarThickness = Config.ChatWindowScrollBarThickness,
			VerticalScrollBarInset = if FFlagExpChatScrollbarInset then Enum.ScrollBarInset.Always else nil,
			ScrollingDirection = if FFlagExpChatLimitScrollingV2Window then Enum.ScrollingDirection.Y else nil,
			Selectable = false,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.new(),
			[React.Change.CanvasPosition] = callback3,
			[React.Change.AbsoluteWindowSize] = callback4,
		}, {
			contentPadding =
				if paddingTop ~= nil then React.createElement("UIPadding", {
					PaddingTop = paddingTop,
				}) else nil,

			messages = React.createElement(React.Fragment, nil, signalState),
		}),
	})
end

return React.memo(BottomLockedScrollViewV3)