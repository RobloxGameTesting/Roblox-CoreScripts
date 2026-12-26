-- 11 of 11 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Object = LuauPolyfill.Object

local Promise = require(Packages.Promise)

local exports = {}

local React = require(Packages.React)

local useRef = React.useRef
local useState = React.useState

local View = require(srcWorkspace.Components.View.View)
local FlatList = require(script.Parent.FlatList)

local function _getLength(horizontal: boolean?) -- 2 equivalent calls inferred from this helper
	return function(vector: Vector2): number
		return if horizontal then vector.X else vector.Y
	end
end

local BidirectionalFlatList = React.forwardRef(function(props, ref)
	local function promiseFn()
		return Promise.resolve()
	end

	if props.activityIndicatorColor ~= nil then
		local _activityIndicatorColor = props.activityIndicatorColor
	end
	local autoscrollToTopThreshold =
		if props.autoscrollToTopThreshold == nil then 100 else props.autoscrollToTopThreshold
	local data = props.data
	local enableAutoscrollToTop = props.enableAutoscrollToTop
	local FooterLoadingIndicator = props.FooterLoadingIndicator
	local HeaderLoadingIndicator = props.HeaderLoadingIndicator
	local ListHeaderComponent = props.ListHeaderComponent
	local ListFooterComponent = props.ListFooterComponent
	local onEndReached = if props.onEndReached == nil then promiseFn else props.onEndReached
	local onEndReachedThreshold = if props.onEndReachedThreshold == nil then 10 else props.onEndReachedThreshold
	local onScroll = props.onScroll
	local onStartReached = if props.onStartReached == nil then promiseFn else props.onStartReached
	local onStartReachedThreshold = if props.onStartReachedThreshold == nil then 10 else props.onStartReachedThreshold
	local showDefaultLoadingIndicators = props.showDefaultLoadingIndicators == nil or props.showDefaultLoadingIndicators

	local enableRetryOnStartReached = props.enableRetryOnStartReached ~= nil and props.enableRetryOnStartReached
	local enableRetryOnEndReached = props.enableRetryOnEndReached ~= nil and props.enableRetryOnEndReached

	local onStartReachedInProgress, setOnStartReachedInProgress = useState(false)
	local onEndReachedInProgress, setOnEndReachedInProgress = useState(false)
	local scrollCount, setScrollCount = useState(0)
	local onStartReachedTracker = useRef({})
	local onEndReachedTracker = useRef({})
	local onStartReachedInPromise = useRef(nil)
	local onEndReachedInPromise = useRef(nil)

	local function maybeCallOnStartReached()
		if data and #data > 0 and onStartReachedTracker.current[#data] then
			return
		end

		local hasScrolled = if props.inverted then scrollCount >= 3 else scrollCount >= 1
		if not hasScrolled then
			return
		end

		if data and #data > 0 and hasScrolled then
			onStartReachedTracker.current[#data] = true
		end

		setOnStartReachedInProgress(true)
		local function p()
			return Promise.new(function(resolve)
				onStartReachedInPromise.current = nil
				setOnStartReachedInProgress(false)
				resolve()
			end)
		end

		if onEndReachedInPromise.current then
			onEndReachedInPromise.current:andThen(function()
				onStartReachedInPromise.current = onStartReached():andThen(p)
			end)
		else
			onStartReachedInPromise.current = onStartReached():andThen(p)
		end
	end

	local function maybeCallOnEndReached()
		if data and #data > 0 and onEndReachedTracker.current[#data] then
			return
		end

		local hasScrolled = if props.inverted then scrollCount >= 3 else scrollCount >= 1
		if not hasScrolled then
			return
		end

		if data and #data > 0 and hasScrolled then
			onEndReachedTracker.current[#data] = true
		end

		setOnEndReachedInProgress(true)
		local function p()
			return Promise.new(function(resolve)
				onEndReachedInPromise.current = nil
				setOnEndReachedInProgress(false)
				resolve()
			end)
		end

		if onStartReachedInPromise.current then
			onStartReachedInPromise.current:andThen(function()
				onEndReachedInPromise.current = onEndReached():andThen(p)
			end)
		else
			onEndReachedInPromise.current = onEndReached():andThen(p)
		end
	end

	local function handleScroll(rbx)
		setScrollCount(function(x)
			return x + 1
		end)

		if onScroll then
			onScroll(rbx)
		end

		local content = rbx:GetChildren()[1]
		local getLength = _getLength(props.horizontal) -- inferred equivalent call
		local visibleLength = getLength(rbx.AbsoluteSize)
		local contentLength = getLength(content.AbsoluteSize)
		local offset
		if props.inverted then
			offset = getLength(rbx.AbsoluteCanvasSize) - getLength(rbx.CanvasPosition) - visibleLength
		else
			offset = getLength(rbx.CanvasPosition)
		end

		local isScrollAtStart = offset < onStartReachedThreshold
		local isScrollAtEnd = contentLength - visibleLength - offset < onEndReachedThreshold

		if isScrollAtStart then
			maybeCallOnStartReached()
		elseif enableRetryOnStartReached and data and #data > 0 and onStartReachedTracker.current[#data] then
			onStartReachedTracker.current[#data] = false
		end

		if isScrollAtEnd then
			maybeCallOnEndReached()
		elseif enableRetryOnEndReached and data and #data > 0 and onEndReachedTracker.current[#data] then
			onEndReachedTracker.current[#data] = false
		end
	end

	local function renderHeaderLoadingIndicator()
		if not showDefaultLoadingIndicators then
			if ListHeaderComponent then
				return React.createElement(ListHeaderComponent, nil)
			end
			return nil
		end

		if not onStartReachedInProgress then
			return nil
		end

		if HeaderLoadingIndicator then
			return React.createElement(HeaderLoadingIndicator, nil)
		end

		if _G.__DEV__ then
			warn("default activity indicator not available")
		end
		return nil
	end

	local function renderFooterLoadingIndicator()
		if not showDefaultLoadingIndicators then
			if ListFooterComponent then
				return React.createElement(ListFooterComponent, nil)
			end
			return nil
		end

		if not onEndReachedInProgress then
			return nil
		end

		if FooterLoadingIndicator then
			return React.createElement(FooterLoadingIndicator, nil)
		end

		if _G.__DEV__ then
			warn("default activity indicator not available")
		end
		return nil
	end

	return React.createElement(
		React.Fragment,
		nil,
		React.createElement(
			FlatList,
			Object.assign(table.clone(props), {
				renderItem = function(ref_)
					local item = ref_.item
					return React.createElement(View, {
						onLayout = function(rbx)
							local scrollRef
							if ref and ref.current then
								scrollRef = ref.current._listRef._scrollRef.getNativeScrollRef()._nativeRef.current
							end

							local getLength = _getLength(props.horizontal) -- inferred equivalent call

							if item.shouldResizeOnMount and scrollRef then
								local itemLength = getLength(rbx.AbsoluteSize)

								if itemLength <= 0 or scrollRef == nil then
									item.shouldResizeOnMount = false
									return
								end

								local canvasPosition = scrollRef.CanvasPosition
								local windowSize = scrollRef.AbsoluteSize
								local canvasSize = scrollRef.AbsoluteCanvasSize

								local autoScrollThreshold
								if enableAutoscrollToTop then
									autoScrollThreshold = autoscrollToTopThreshold
								end

								if autoScrollThreshold then
									local currentOffset
									if props.inverted then
										currentOffset = getLength(canvasSize) - getLength(canvasPosition) - getLength(
											windowSize
										)
									else
										currentOffset = getLength(canvasPosition)
									end

									if autoScrollThreshold > currentOffset then
										item.shouldResizeOnMount = false
										if props.inverted then
											scrollRef.CanvasPosition = if props.horizontal
												then Vector2.new(
													getLength(canvasSize) - getLength(windowSize),
													scrollRef.CanvasPosition.Y
												)
												else Vector2.new(
													scrollRef.CanvasPosition.X,
													getLength(canvasSize) - getLength(windowSize)
												)
										elseif props.horizontal then
											scrollRef.CanvasPosition = Vector2.new(0, scrollRef.CanvasPosition.Y)
										else
											scrollRef.CanvasPosition = Vector2.new(scrollRef.CanvasPosition.X, 0)
										end
										return
									end
								end
								local nextCanvasPosition
								if props.inverted then
									nextCanvasPosition = if props.horizontal
										then Vector2.new(canvasPosition.X - itemLength, canvasPosition.Y)
										else Vector2.new(canvasPosition.X, canvasPosition.Y - itemLength)
								elseif props.horizontal then
									nextCanvasPosition = Vector2.new(canvasPosition.X + itemLength, canvasPosition.Y)
								else
									nextCanvasPosition = Vector2.new(canvasPosition.X, canvasPosition.Y + itemLength)
								end

								item.shouldResizeOnMount = false
								scrollRef.CanvasPosition = nextCanvasPosition
							end
						end,
						AutomaticSize = if props.horizontal then Enum.AutomaticSize.X else Enum.AutomaticSize.Y,
						Size = if props.horizontal then UDim2.new(0, 0, 1, 0) else UDim2.new(1, 0, 0, 0),
						BorderSizePixel = 0,
						name = "resize",
					}, { child = props.renderItem(ref_) })
				end,

				ref = ref,
				ListHeaderComponent = renderHeaderLoadingIndicator,
				ListFooterComponent = renderFooterLoadingIndicator,
				onEndReached = Object.None,
				onScroll = handleScroll,
				maintainVisibleContentPosition = {
					autoscrollToTopThreshold = if enableAutoscrollToTop then autoscrollToTopThreshold else nil,
					minIndexForVisible = 1,
				},
			})
		)
	)
end)

exports.BidirectionalFlatList = BidirectionalFlatList

return exports