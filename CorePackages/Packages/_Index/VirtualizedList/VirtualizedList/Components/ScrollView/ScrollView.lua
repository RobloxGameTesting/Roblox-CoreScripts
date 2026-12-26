-- 42 of 44 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there; others: the main chunk and 1 more

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Map = LuauPolyfill.Map
local Object = LuauPolyfill.Object
local console = LuauPolyfill.console
local setTimeout = LuauPolyfill.setTimeout

local HttpService = game:GetService("HttpService")

local AnimatedImplementation = {
	Value = {
		new = function(...)
			return {
				setOffset = function(self, _) end,
				interpolate = function(_, ...) end,
			}
		end,
	},
	attachNativeEvent = function(...)
		return nil
	end,
}

local Dimensions = {
	get = function(...)
		return { height = 100 }
	end,
}

local Platform
Platform = {
	OS = "roblox",
	select = function(byOs)
		return byOs[Platform.OS]
	end,
}

local React = require(parent.React)

local ReactNative = {
	findNodeHandle = function(...)
		return nil
	end,
}

local ScrollViewStickyHeader = require(script.Parent.ScrollViewStickyHeader)
local StyleSheet = require(Package.StyleSheet.StyleSheet)

local View = require(script.Parent.Parent.View.View)

local UIManager = {
	measureLayout = function(...) end,
}

local Keyboard = {
	addListener = function(...)
		return nil
	end,
}

local FrameRateLogger = {
	beginScroll = function(...)
		warn("FrameRateLogger.beginScroll not implemented")
	end,
	endScroll = function(...)
		warn("FrameRateLogger.endScroll not implemented")
	end,
}

local TextInputState = {
	blurTextInput = function(...)
		warn("TextInputState.blurTextInput not implemented")
	end,
	currentlyFocusedInput = function(...)
		warn("TextInputState.currentlyFocusedInput not implemented")
		return nil
	end,
	isTextInput = function(...)
		warn("TextInputState.isTextInput not implemented")
		return nil
	end,
}

local function dismissKeyboard() -- 1 equivalent call inferred from this helper
	warn("dismissKeyboard not implemented")
end

local function _(p)
	return p
end

local invariant = require(Package.jsUtils.invariant)
local processDecelerationRate = require(script.Parent.processDecelerationRate)

local function splitLayoutProps(style) -- 1 equivalent call inferred from this helper
	return { outer = style, inner = style }
end

local setAndForwardRef = require(script.Parent.Parent.Parent.Utilities.setAndForwardRef)

local ScrollViewContext2 = require(script.Parent.ScrollViewContext)
local ScrollViewContext = ScrollViewContext2.default
local HORIZONTAL = ScrollViewContext2.HORIZONTAL
local VERTICAL = ScrollViewContext2.VERTICAL
local ScrollViewStickyHeader2 = require(script.Parent.ScrollViewStickyHeader)

local Commands = require(script.Parent.ScrollViewCommands).default

local ScrollContentViewNativeComponent = require(script.Parent.ScrollContentViewNativeComponent)
local ScrollViewNativeComponent = require(script.Parent.ScrollViewNativeComponent)

local styles

local v
if Platform.OS == "android" then
	v = {
		NativeHorizontalScrollViewTuple = {
			"Frame",
			"Frame",
		},
		NativeVerticalScrollViewTuple = { ScrollViewNativeComponent, View },
	}
else
	v = {
		NativeHorizontalScrollViewTuple = { ScrollViewNativeComponent, ScrollContentViewNativeComponent },
		NativeVerticalScrollViewTuple = { ScrollViewNativeComponent, ScrollContentViewNativeComponent },
	}
end

local NativeHorizontalScrollViewTuple = v.NativeHorizontalScrollViewTuple
local NativeVerticalScrollViewTuple = v.NativeVerticalScrollViewTuple

local ScrollView = React.Component:extend("ScrollView")
ScrollView.Context = ScrollViewContext

function ScrollView:init(props)
	self.props = props

	self._scrollAnimatedValueAttachment = nil
	self._stickyHeaderRefs = Map.new()
	self._headerLayoutYs = Map.new()

	self._keyboardWillOpenTo = nil
	self._additionalScrollOffset = 0
	self._isTouching = false
	self._lastMomentumScrollBeginTime = 0
	self._lastMomentumScrollEndTime = 0

	self._observedScrollSinceBecomingResponder = false
	self._becameResponderWhileAnimating = false
	self._preventNegativeScrollOffset = nil

	self._animated = nil

	self._subscriptionKeyboardWillShow = nil
	self._subscriptionKeyboardWillHide = nil
	self._subscriptionKeyboardDidShow = nil
	self._subscriptionKeyboardDidHide = nil

	self.state = { layoutHeight = nil }
	self._listLayoutRef = React.createRef()

	self._setNativeRef = setAndForwardRef({
		getForwardedRef = function()
			return self.props.scrollViewRef
		end,
		setLocalRef = function(ref)
			self._scrollViewRef = ref

			if ref ~= nil then
				ref.getScrollResponder = self.getScrollResponder
				ref.getScrollableNode = self.getScrollableNode
				ref.getInnerViewNode = self.getInnerViewNode
				ref.getInnerViewRef = self.getInnerViewRef
				ref.getNativeScrollRef = self.getNativeScrollRef
				ref.scrollTo = self.scrollTo
				ref.scrollToEnd = self.scrollToEnd
				ref.flashScrollIndicators = self.flashScrollIndicators
				ref.scrollResponderZoomTo = self.scrollResponderZoomTo
				ref.scrollResponderScrollNativeHandleToKeyboard = self.scrollResponderScrollNativeHandleToKeyboard
			end

			return nil
		end,
	})

	function self.getScrollResponder()
		return self
	end

	function self.getScrollableNode()
		return ReactNative:findNodeHandle(self._scrollViewRef)
	end

	function self.getInnerViewNode()
		return ReactNative:findNodeHandle(self._innerViewRef)
	end

	function self.getInnerViewRef()
		return self._innerViewRef
	end

	function self.getNativeScrollRef()
		return self._scrollViewRef
	end

	function self.scrollTo(options)
		local x, y, animated

		if options ~= nil then
			y = options.y
			x = options.x
			animated = options.animated
		end

		if self._scrollViewRef == nil or self._scrollViewRef._nativeRef.current == nil then
			return
		end

		Commands.scrollTo(
			self._scrollViewRef,
			Boolean.toJSBoolean(x) and x or 0,
			Boolean.toJSBoolean(y) and y or 0,
			not not animated
		)
	end

	function self.scrollToEnd(options)
		local animated = (options ~= nil and options.animated) ~= false
		if self._scrollViewRef == nil then
			return
		end
		Commands.scrollToEnd(self._scrollViewRef, animated)
	end

	function self.flashScrollIndicators()
		if self._scrollViewRef == nil then
			return
		end
		Commands.flashScrollIndicators(self._scrollViewRef)
	end

	function self.scrollResponderScrollNativeHandleToKeyboard(
		nodeHandle,
		additionalOffset: number?,
		preventNegativeScrollOffset: boolean?
	)
		self._additionalScrollOffset = Boolean.toJSBoolean(additionalOffset) and additionalOffset or 0
		self._preventNegativeScrollOffset = Boolean.toJSBoolean(preventNegativeScrollOffset)

		if self._innerViewRef == nil then
			return
		end

		if typeof(nodeHandle) == "number" then
			UIManager:measureLayout(
				nodeHandle,
				ReactNative:findNodeHandle(self),
				self._textInputFocusError,
				self._inputMeasureAndScrollToKeyboard
			)
		else
			nodeHandle:measureLayout(
				self._innerViewRef,
				self._inputMeasureAndScrollToKeyboard,
				self._textInputFocusError
			)
		end
	end

	function self.scrollResponderZoomTo(rect, animated: boolean?)
		invariant(Platform.OS == "ios", "zoomToRect is not implemented")
		if Array.indexOf(Object.keys(rect), "animated") ~= -1 then
			self._animated = rect.animated
			rect.animated = nil
		elseif typeof(animated) ~= "nil" then
			console.warn("`scrollResponderZoomTo` `animated` argument is deprecated. Use `options.animated` instead")
		end

		if self._scrollViewRef == nil then
			return
		end
		Commands.zoomToRect(self._scrollViewRef, rect, animated ~= false)
	end

	function self._inputMeasureAndScrollToKeyboard(left: number, top: number, width: number, height: number)
		local keyboardScreenY = Dimensions:get("window").height
		local function scrollTextInputIntoVisibleRect()
			if self._keyboardWillOpenTo ~= nil then
				keyboardScreenY = self._keyboardWillOpenTo.endCoordinates.screenY
			end
			local scrollOffsetY = top - keyboardScreenY + height + self._additionalScrollOffset

			if self._preventNegativeScrollOffset == true then
				scrollOffsetY = math.max(0, scrollOffsetY)
			end
			self.scrollTo({ x = 0, y = scrollOffsetY, animated = true })

			self._additionalScrollOffset = 0
			self._preventNegativeScrollOffset = false
		end

		if self._keyboardWillOpenTo == nil then
			setTimeout(function()
				scrollTextInputIntoVisibleRect()
			end, 0)
		else
			scrollTextInputIntoVisibleRect()
		end
	end

	function self._handleScroll(rbx)
		if _G.__DEV__ and self.props.onScroll and self.props.scrollEventThrottle == nil and Platform.OS == "ios" then
			console.log(
				"You specified `onScroll` on a <ScrollView> but not `scrollEventThrottle`. You will only receive one event. Using `16` you get all the events but be aware that it may cause frame drops, use a bigger number if you don't need as much precision."
			)
		end

		self._observedScrollSinceBecomingResponder = true
		if self.props.onScroll then
			self.props.onScroll(rbx)
		end
	end

	function self._handleLayout(rbx)
		if self.props.invertStickyHeaders == true then
			self:setState({ layoutHeight = rbx.AbsoluteWindowSize.Y })
		end
		if self.props.onLayout then
			self.props.onLayout(rbx)
		end
	end

	function self._overrideAutomaticCanvasSize(width, height)
		if self._scrollViewRef == nil then
			return
		end

		local scrollRef = self._scrollViewRef._nativeRef.current
		if scrollRef == nil then
			return
		end

		if self.props.AutomaticCanvasSize == Enum.AutomaticSize.XY or self.props.AutomaticCanvasSize == nil then
			scrollRef.CanvasSize = UDim2.new(0, width, 0, height)
		elseif self.props.AutomaticCanvasSize == Enum.AutomaticSize.X then
			scrollRef.CanvasSize = UDim2.new(0, width, 0, scrollRef.AbsoluteCanvasSize.Y)
		elseif self.props.AutomaticCanvasSize == Enum.AutomaticSize.Y then
			scrollRef.CanvasSize = UDim2.new(0, scrollRef.AbsoluteCanvasSize.X, 0, height)
		end
	end

	function self._handleContentOnLayout(rbx)
		local width = rbx.AbsoluteSize.X
		local height = rbx.AbsoluteSize.Y
		if self.props.overrideAutomaticCanvasSize then
			self._overrideAutomaticCanvasSize(width, height)
		end

		if self.props.onContentSizeChange then
			self.props.onContentSizeChange(width, height)
		end
	end

	self._scrollViewRef = nil

	self._innerViewRef = nil
	self._setInnerViewRef = setAndForwardRef({
		getForwardedRef = function()
			return self.props.innerViewRef
		end,
		setLocalRef = function(innerViewRef)
			self._innerViewRef = innerViewRef

			return nil
		end,
	})

	function self.scrollResponderKeyboardWillShow(keyboardWillOpenTo)
		self._keyboardWillOpenTo = keyboardWillOpenTo
		if self.props.onKeyboardWillShow then
			self.props.onKeyboardWillShow(keyboardWillOpenTo)
		end
	end

	function self.scrollResponderKeyboardWillHide(e)
		self._keyboardWillOpenTo = nil
		if self.props.onKeyboardWillHide then
			self.props.onKeyboardWillHide(e)
		end
	end

	function self.scrollResponderKeyboardDidShow(keyboardWillOpenTo)
		if Boolean.toJSBoolean(keyboardWillOpenTo) then
			self._keyboardWillOpenTo = keyboardWillOpenTo
		end
		if self.props.onKeyboardDidShow then
			self.props.onKeyboardDidShow(keyboardWillOpenTo)
		end
	end

	function self.scrollResponderKeyboardDidHide(e)
		self._keyboardWillOpenTo = nil
		if self.props.onKeyboardDidHide then
			self.props.onKeyboardDidHide(e)
		end
	end

	function self._handleMomentumScrollBegin(e)
		self._lastMomentumScrollBeginTime = os.clock() * 1000
		if self.props.onMomentumScrollBegin then
			self.props.onMomentumScrollBegin(e)
		end
	end

	function self._handleMomentumScrollEnd(e)
		FrameRateLogger:endScroll()
		self._lastMomentumScrollEndTime = os.clock() * 1000
		if self.props.onMomentumScrollEnd then
			self.props.onMomentumScrollEnd(e)
		end
	end

	function self._handleScrollBeginDrag(rbx)
		FrameRateLogger:beginScroll()
		if Platform.OS == "android" and self.props.keyboardDismissMode == "on-drag" then
			dismissKeyboard() -- inferred equivalent call
		end
		if self.props.onScrollBeginDrag then
			self.props.onScrollBeginDrag(rbx)
		end
	end

	function self._handleScrollEndDrag(rbx, input)
		if not self:_isAnimating() and (not Boolean.toJSBoolean(nil) or (nil).x == 0 and (nil).y == 0) then
			FrameRateLogger:endScroll()
		end
		if self.props.onScrollEndDrag then
			self.props.onScrollEndDrag(rbx, input)
		end
	end

	function self._isAnimating(): boolean
		local v = os.clock() * 1000
		local difference = v - self._lastMomentumScrollEndTime
		return difference < 16
	end

	function self._handleResponderGrant(e)
		self._observedScrollSinceBecomingResponder = false
		if self.props.onResponderGrant then
			self.props.onResponderGrant(e)
		end
		self._becameResponderWhileAnimating = self:_isAnimating()
	end

	function self._handleResponderReject() end

	function self._handleResponderRelease(e)
		self._isTouching = #e.nativeEvent.touches ~= 0
		if self.props.onResponderRelease then
			self.props.onResponderRelease(e)
		end

		if typeof(e.target) == "number" then
			if _G.__DEV__ then
				console.error("Did not expect event target to be a number. Should have been a native component")
			end
			return
		end

		local currentlyFocusedTextInput = TextInputState:currentlyFocusedInput()

		if
			self.props.keyboardShouldPersistTaps ~= true
			and self.props.keyboardShouldPersistTaps ~= "always"
			and self:_keyboardIsDismissible()
			and e.target ~= currentlyFocusedTextInput
			and not self._observedScrollSinceBecomingResponder
			and not self._becameResponderWhileAnimating
		then
			TextInputState:blurTextInput(currentlyFocusedTextInput)
		end
	end

	function self._handleResponderTerminationRequest(): boolean
		return not self._observedScrollSinceBecomingResponder
	end

	function self._handleScrollShouldSetResponder()
		if self.props.disableScrollViewPanResponder == true then
			return false
		end
		return self._isTouching
	end

	function self._handleStartShouldSetResponder(e): boolean
		if self.props.disableScrollViewPanResponder == true then
			return false
		end

		local currentlyFocusedInput = TextInputState:currentlyFocusedInput()

		if
			self.props.keyboardShouldPersistTaps == "handled"
			and self:_keyboardIsDismissible()
			and e.target ~= currentlyFocusedInput
		then
			return true
		end
		return false
	end

	function self._handleStartShouldSetResponderCapture(e): boolean
		if self:_isAnimating() then
			return true
		end

		if self.props.disableScrollViewPanResponder == true then
			return false
		end

		local keyboardShouldPersistTaps = self.props.keyboardShouldPersistTaps
		local keyboardNeverPersistTaps = not Boolean.toJSBoolean(keyboardShouldPersistTaps)
			or keyboardShouldPersistTaps == "never"

		if typeof(e.target) == "number" then
			if _G.__DEV__ then
				console.error("Did not expect event target to be a number. Should have been a native component")
			end

			return false
		end

		if
			keyboardNeverPersistTaps
			and self:_keyboardIsDismissible()
			and e.target ~= nil
			and not Boolean.toJSBoolean(TextInputState:isTextInput(e.target))
		then
			return true
		end

		return false
	end

	function self._keyboardIsDismissible()
		local currentlyFocusedInput = TextInputState:currentlyFocusedInput()

		local hasFocusedTextInput = currentlyFocusedInput ~= nil and TextInputState:isTextInput(currentlyFocusedInput)

		local softKeyboardMayBeOpen = self._keyboardWillOpenTo ~= nil or Platform.OS == "android"
		return hasFocusedTextInput and softKeyboardMayBeOpen
	end

	function self._handleTouchEnd(rbx, input)
		self._isTouching = false

		if self.props.onTouchEnd then
			self.props.onTouchEnd(rbx, input)
		end
	end

	function self._handleTouchCancel(rbx, input)
		self._isTouching = false

		if self.props.onTouchCancel then
			self.props.onTouchCancel(rbx, input)
		end
	end

	function self._handleTouchStart(rbx, input)
		self._isTouching = true
		if self.props.onTouchStart then
			self.props.onTouchStart(rbx, input)
		end
	end

	function self._handleTouchMove(rbx, input)
		if self.props.onTouchMove then
			self.props.onTouchMove(rbx, input)
		end
	end

	self._scrollAnimatedValue = AnimatedImplementation.Value.new(
		if self.props.contentOffset and Boolean.toJSBoolean(self.props.contentOffset.y) then self.props.contentOffset.y else 0
	)

	self._scrollAnimatedValue:setOffset(
		if self.props.contentInset and Boolean.toJSBoolean(self.props.contentInset.top) then self.props.contentInset.top else 0
	)
end

function ScrollView:componentDidMount()
	if typeof(self.props.keyboardShouldPersistTaps) == "boolean" then
		console.warn(
			("'keyboardShouldPersistTaps={%s}' is deprecated. "):format(
				self.props.keyboardShouldPersistTaps == true and "true" or "false"
			) .. ("Use 'keyboardShouldPersistTaps=\"%s\"' instead"):format(
				Boolean.toJSBoolean(self.props.keyboardShouldPersistTaps) and "always" or "never"
			)
		)
	end

	self._keyboardWillOpenTo = nil
	self._additionalScrollOffset = 0

	self._subscriptionKeyboardWillShow = Keyboard:addListener("keyboardWillShow", self.scrollResponderKeyboardWillShow)
	self._subscriptionKeyboardWillHide = Keyboard:addListener("keyboardWillHide", self.scrollResponderKeyboardWillHide)
	self._subscriptionKeyboardDidShow = Keyboard:addListener("keyboardDidShow", self.scrollResponderKeyboardDidShow)
	self._subscriptionKeyboardDidHide = Keyboard:addListener("keyboardDidHide", self.scrollResponderKeyboardDidHide)
	self:_updateAnimatedNodeAttachment()
end

function ScrollView:componentDidUpdate(prevProps)
	local prevContentInsetTop = if prevProps.contentInset then prevProps.contentInset.top else 0
	local newContentInsetTop = if self.props.contentInset then self.props.contentInset.top else 0
	if prevContentInsetTop ~= newContentInsetTop then
		self._scrollAnimatedValue:setOffset(Boolean.toJSBoolean(newContentInsetTop) and newContentInsetTop or 0)
	end

	self:_updateAnimatedNodeAttachment()
end

function ScrollView:componentWillUnmount()
	if self._subscriptionKeyboardWillShow ~= nil then
		self._subscriptionKeyboardWillShow:remove()
	end
	if self._subscriptionKeyboardWillHide ~= nil then
		self._subscriptionKeyboardWillHide:remove()
	end
	if self._subscriptionKeyboardDidShow ~= nil then
		self._subscriptionKeyboardDidShow:remove()
	end
	if self._subscriptionKeyboardDidHide ~= nil then
		self._subscriptionKeyboardDidHide:remove()
	end

	if self._scrollAnimatedValueAttachment then
		self._scrollAnimatedValueAttachment:detach()
	end
end

function ScrollView._textInputFocusError()
	console.warn("Error measuring text field.")
end

function ScrollView._getKeyForIndex(index, childArray)
	local child = childArray[index]
	return child and child.key
end

function ScrollView:_updateAnimatedNodeAttachment()
	if self._scrollAnimatedValueAttachment then
		self._scrollAnimatedValueAttachment:detach()
	end
	if self.props.stickyHeaderIndices and #self.props.stickyHeaderIndices > 0 then
		self._scrollAnimatedValueAttachment = AnimatedImplementation:attachNativeEvent(
			self._scrollViewRef,
			"onScroll",
			{ { nativeEvent = { contentOffset = { y = self._scrollAnimatedValue } } } }
		)
	end
end

function ScrollView:_setStickyHeaderRef(key: string, ref)
	if Boolean.toJSBoolean(ref) then
		self._stickyHeaderRefs:set(key, ref)
	else
		self._stickyHeaderRefs:delete(key)
	end
end

function ScrollView:_onStickyHeaderLayout(index, event, key)
	local stickyHeaderIndices = self.props.stickyHeaderIndices
	if not stickyHeaderIndices then
		return
	end
	local childArray = React.Children.toArray(self.props.children)
	if key ~= self._getKeyForIndex(index, childArray) then
		return
	end
	local layoutY = event.nativeEvent.layout.y
	self._headerLayoutYs:set(key, layoutY)

	local indexOfIndex = Array.indexOf(stickyHeaderIndices, index)
	local previousHeaderIndex = stickyHeaderIndices[indexOfIndex - 1]
	if previousHeaderIndex ~= nil then
		local previousHeader = self._stickyHeaderRefs:get(self._getKeyForIndex(previousHeaderIndex, childArray))
		if Boolean.toJSBoolean(previousHeader) and previousHeader.setNextHeaderY then
			previousHeader:setNextHeaderY(layoutY)
		end
	end
end

function ScrollView:render()
	local NativeDirectionalScrollView, NativeDirectionalScrollContentView = table.unpack(
		if self.props.horizontal == true then NativeHorizontalScrollViewTuple else NativeVerticalScrollViewTuple,
		1,
		2
	)

	local contentContainerStyle = self.props.contentContainerStyle

	if _G.__DEV__ and self.props.style ~= nil then
		local style = self.props.style
		local childLayoutProps = Array.filter({ "alignItems", "justifyContent" }, function(prop)
			return type(style) == "table" and style[prop] ~= nil
		end)

		invariant(
			#childLayoutProps == 0,
			"ScrollView child layout (" .. HttpService:JSONEncode(childLayoutProps)
				.. ") must be applied through the contentContainerStyle prop."
		)
	end

	local contentSizeChangeProps
	if self.props.onContentSizeChange ~= nil then
		contentSizeChangeProps = { onLayout = self._handleContentOnLayout }
	end

	local stickyHeaderIndices = self.props.stickyHeaderIndices

	local children = self.props.children

	if stickyHeaderIndices ~= nil and #stickyHeaderIndices > 0 then
		local childArray = React.Children.toArray(self.props.children)

		children = Array.map(childArray, function(child, index)
			local indexOfIndex = if Boolean.toJSBoolean(child) then Array.indexOf(stickyHeaderIndices, index) else -1
			if indexOfIndex > -1 then
				local key = child.key
				local nextIndex = stickyHeaderIndices[indexOfIndex + 1]
				local StickyHeaderComponent
				if self.props.StickyHeaderComponent then
					StickyHeaderComponent = self.props.StickyHeaderComponent
				else
					StickyHeaderComponent = ScrollViewStickyHeader
				end

				return (React.createElement(StickyHeaderComponent, {
					Name = "StickyHeaderComponent",
					key = key,
					nativeID = "StickyHeader-" .. tostring(key),
					ref = function(ref)
						return self:_setStickyHeaderRef(key, ref)
					end,
					nextHeaderLayoutY = self._headerLayoutYs:get(self._getKeyForIndex(nextIndex, childArray)),
					onLayout = function(event)
						return self:_onStickyHeaderLayout(index, event, key)
					end,
					scrollAnimatedValue = self._scrollAnimatedValue,
					inverted = self.props.invertStickyHeaders,
					hiddenOnScroll = self.props.stickyHeaderHiddenOnScroll,
					scrollViewHeight = self.state.layoutHeight,
				}, child))
			end
			return child
		end)
	end

	children = React.createElement(
		ScrollViewContext.Provider,
		{ value = if self.props.horizontal == true then HORIZONTAL else VERTICAL },
		React.createElement("UIListLayout", {
			ref = self._listLayoutRef,
			key = "layout",
			Name = self.props.horizontal and "HorizontalLayout" or "VerticalLayout",
			FillDirection = if self.props.horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
			VerticalAlignment = if self.props.horizontal
				then Enum.VerticalAlignment.Center
				elseif self.props.layoutStyle
				then self.props.layoutStyle.VerticalAlignment
				else Enum.VerticalAlignment.Top,
			HorizontalAlignment = if self.props.horizontal
				then (if self.props.layoutStyle then self.props.layoutStyle.HorizontalAlignment else Enum.HorizontalAlignment.Left)
				else Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		children
	)

	local hasStickyHeaders = Array.isArray(stickyHeaderIndices) and #stickyHeaderIndices > 0

	local contentContainer = React.createElement(
		NativeDirectionalScrollContentView,
		Object.assign({}, contentSizeChangeProps, { ref = self._setInnerViewRef }, {
			style = contentContainerStyle,
			Size = if self.props.horizontal then UDim2.new(0, 0, 1, 0) else UDim2.new(1, 0, 0, 0),
			AutomaticSize = if self.props.horizontal then Enum.AutomaticSize.X else Enum.AutomaticSize.Y,

			removeClippedSubviews = (Platform.OS ~= "android" or not hasStickyHeaders)
				and self.props.removeClippedSubviews,
			collapsable = false,
		}),
		children
	)

	local alwaysBounceHorizontal
	if self.props.alwaysBounceHorizontal ~= nil then
		alwaysBounceHorizontal = self.props.alwaysBounceHorizontal
	else
		alwaysBounceHorizontal = self.props.horizontal
	end

	local alwaysBounceVertical
	if self.props.alwaysBounceVertical ~= nil then
		alwaysBounceVertical = self.props.alwaysBounceVertical
	else
		alwaysBounceVertical = not self.props.horizontal
	end

	local baseStyle = if self.props.horizontal == true then styles.baseHorizontal else styles.baseVertical

	local props = Object.assign(table.clone(self.props), {
		alwaysBounceHorizontal = alwaysBounceHorizontal,
		alwaysBounceVertical = alwaysBounceVertical,
		style = StyleSheet.compose(baseStyle, self.props.style),

		onContentSizeChange = Object.None,
		onLayout = self._handleLayout,
		onMomentumScrollBegin = self._handleMomentumScrollBegin,
		onMomentumScrollEnd = self._handleMomentumScrollEnd,
		onResponderGrant = self._handleResponderGrant,
		onResponderReject = self._handleResponderReject,
		onResponderRelease = self._handleResponderRelease,
		onResponderTerminationRequest = self._handleResponderTerminationRequest,
		onScrollBeginDrag = self._handleScrollBeginDrag,
		onScrollEndDrag = self._handleScrollEndDrag,
		onScrollShouldSetResponder = self._handleScrollShouldSetResponder,
		onStartShouldSetResponder = self._handleStartShouldSetResponder,
		onStartShouldSetResponderCapture = self._handleStartShouldSetResponderCapture,
		onTouchEnd = self._handleTouchEnd,
		onTouchMove = self._handleTouchMove,
		onTouchStart = self._handleTouchStart,
		onTouchCancel = self._handleTouchCancel,
		onScroll = self._handleScroll,
		scrollEventThrottle = if hasStickyHeaders then 1 else self.props.scrollEventThrottle,
		sendMomentumEvents = if self.props.onMomentumScrollBegin or self.props.onMomentumScrollEnd then true else false,

		snapToStart = self.props.snapToStart ~= false,

		snapToEnd = self.props.snapToEnd ~= false,

		pagingEnabled = Platform.select({
			ios = self.props.pagingEnabled == true
				and self.props.snapToInterval == nil
				and self.props.snapToOffsets == nil,

			android = self.props.pagingEnabled == true
				or self.props.snapToInterval ~= nil
				or self.props.snapToOffsets ~= nil,
		}),
		AutomaticCanvasSize = if self.props.overrideAutomaticCanvasSize then Enum.AutomaticSize.None else nil,
	})

	local decelerationRate = self.props.decelerationRate

	if decelerationRate ~= nil then
		props.decelerationRate = processDecelerationRate(decelerationRate)
	end

	local refreshControl = self.props.refreshControl

	if Boolean.toJSBoolean(refreshControl) then
		if Platform.OS == "ios" or Platform.OS == "roblox" then
			return React.createElement(
				NativeDirectionalScrollView,
				Object.assign(table.clone(props), { ref = self._setNativeRef }),
				refreshControl,
				contentContainer
			)
		elseif Platform.OS == "android" then
			local ref = splitLayoutProps(props.style) -- inferred equivalent call
			local outer, inner = ref.outer, ref.inner

			return React.cloneElement(
				refreshControl,
				Object.assign({ style = StyleSheet.compose(baseStyle, outer) }),
				React.createElement(
					NativeDirectionalScrollView,
					Object.assign({}, props, {
						style = StyleSheet.compose(baseStyle, inner),
						ref = self._setNativeRef,
					}),
					contentContainer
				)
			)
		end
	end

	props.ref = self._setNativeRef

	return React.createElement(NativeDirectionalScrollView, props, contentContainer)
end

styles = StyleSheet.create({
	baseVertical = { ScrollingDirection = Enum.ScrollingDirection.Y },
	baseHorizontal = { ScrollingDirection = Enum.ScrollingDirection.X },
})

local function Wrapper(props, ref)
	return React.createElement(ScrollView, Object.assign(table.clone(props), { scrollViewRef = ref }))
end

local forwardRef = React.forwardRef(Wrapper)

forwardRef.Context = ScrollViewContext

forwardRef.displayName = "ScrollView"

return forwardRef