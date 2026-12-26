local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local DateTimeCalendarViewUtilities = require(script.Parent.Parent.Utilities.DateTimeCalendarViewUtilities)
local DateTimeLayoutUtilities = require(script.Parent.Parent.Utilities.DateTimeLayoutUtilities)
local DateTimeUtilities = require(script.Parent.Parent.DateTimeUtilities)

local ScrollView = require(Foundation.Components.ScrollView)
local StateLayerMode = require(Foundation.Enums.StateLayerMode)
local Text = require(Foundation.Components.Text)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = { testId = "--foundation-time-list" }

local function TimeList(p)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local size_900 = tokens.Size.Size_900
	local width = result.width or UDim.new(0, DateTimeLayoutUtilities.TIME_LIST_WIDTH)
	local ref = React.useRef(nil)

	local ref2 = React.useRef(false)
	local ref3 = React.useRef(true)
	local ref4 = React.useRef(nil)

	local v2, v3 = React.useMemo(function()
		local dateTime = result.dateTime or result.dayAnchor or DateTime.now()
		return DateTimeCalendarViewUtilities.getTimeSlotsForDay(dateTime)
	end, { result.dateTime, result.dayAnchor })

	local id = if result.dateTime then v3 else nil

	local function getTimeKey(id: number?): string? -- 1 equivalent call inferred from this helper
		if id == nil then
			return nil
		end
		local localTime = DateTimeUtilities.toLocalTime(DateTime.fromUnixTimestamp(id))
		return string.format("%02d:%02d", localTime.Hour, localTime.Minute)
	end

	React.useEffect(function()
		local timeKey = getTimeKey(id) -- inferred equivalent call

		if ref2.current then
			ref2.current = false
			ref4.current = timeKey
			ref3.current = false
			return
		end

		local current = ref.current
		if not current then
			return
		end

		local refCurrent = ref3.current
		ref3.current = false

		if timeKey == nil then
			ref4.current = nil
			return
		end

		if timeKey == ref4.current then
			return
		end

		if not refCurrent and ref4.current == nil then
			ref4.current = timeKey
			return
		end

		ref4.current = timeKey

		local timeSlotIndex = DateTimeCalendarViewUtilities.getTimeSlotIndex(v2, id)
		if not timeSlotIndex then
			return
		end
		local sum = (timeSlotIndex - 1) * size_900 - result.height / 2 + size_900 / 2
		current.CanvasPosition = Vector2.new(0, math.max(0, sum))
	end, { id, v2, size_900, result.height })

	local children = {}
	for layoutOrder, v4 in v2 do
		local flag = v4.id == id
		children[`slot-{v4.id}`] = React.createElement(Text, {
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, size_900),
			Text = v4.text,
			textStyle = if flag then tokens.Inverse.Content.Emphasis else nil,
			backgroundStyle = if flag then tokens.Color.System.Contrast else nil,
			stateLayer = {
				mode = if flag then StateLayerMode.Inverse else StateLayerMode.Default,
			},
			onActivated = function()
				ref2.current = true
				result.onItemChanged(v4.id)
			end,
			tag = "size-full-0 auto-y padding-x-medium text-body-medium text-align-x-left text-align-y-center radius-medium",
			testId = `{result.testId}--slot-{layoutOrder}`,
		})
	end

	return React.createElement(ScrollView, {
		LayoutOrder = result.LayoutOrder,
		Size = UDim2.new(width.Scale, width.Offset, 0, result.height),
		layout = {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
		},
		scroll = {
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.fromOffset(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
		},
		scrollingFrameRef = ref,
		testId = result.testId,
	}, children)
end

return TimeList