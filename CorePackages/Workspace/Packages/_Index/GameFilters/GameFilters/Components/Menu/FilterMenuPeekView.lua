local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local AppCommonLib = require(parent.AppCommonLib)
local DiscoveryTypes = require(parent.DiscoveryTypes)
local PeekView = require(parent.PeekView)
local peekView = PeekView.PeekView
local PeekViewState = PeekView.PeekViewState
local React = require(parent.React)
local Signal = AppCommonLib.Signal

local useNavigation = require(parent.Navigation).useNavigation
local useNavigationProps = require(parent.RobloxAppNavigation).useNavigationProps

local FilterClickButtonName = require(GameFilters.Analytics.FilterClickButtonName)
local FilterMenuActionBar = require(GameFilters.Components.Menu.FilterMenuActionBar)
local FilterMenuHeader = require(GameFilters.Components.Menu.FilterMenuHeader)
local FilterMenuOptions = require(GameFilters.Components.Menu.FilterMenuOptions)
local useTopBarHeightSelector = require(GameFilters.Components.Menu.useTopBarHeightSelector)
local getOptionContextTag = require(GameFilters.Analytics.getOptionContextTag)

local FFlagLuaAppChartsFilterOptionTextTag = require(parent.SharedFlags).FFlagLuaAppChartsFilterOptionTextTag

local function FilterMenuPeekView()
	local navigationProps = useNavigationProps(function(_, data)
		return {
			filter = data.filter,
			onFilterApplied = data.onFilterApplied,
			onFilterMenuClosed = data.onFilterMenuClosed,
			sendFilterClick = data.sendFilterClick,
		}
	end)

	local filter = navigationProps.filter

	local selectedOptionId, setSelectedOptionId = React.useState(filter.selectedOptionId)

	local ref = React.useRef(false)

	local navigation = useNavigation()

	local viewStateChanged = React.useCallback(function(p, _)
		if p == PeekViewState.Closed or p == PeekViewState.Hidden then
			navigation.goBack()
			navigationProps.onFilterMenuClosed()

			if not ref.current then
				navigationProps.sendFilterClick(
					FilterClickButtonName.ClosePeekView,
					filter.selectedOptionId,
					selectedOptionId,
					if FFlagLuaAppChartsFilterOptionTextTag then getOptionContextTag(filter, filter.selectedOptionId) else nil,
					if FFlagLuaAppChartsFilterOptionTextTag then getOptionContextTag(filter, selectedOptionId) else nil,
					true
				)
			end
		end
	end, {
		if FFlagLuaAppChartsFilterOptionTextTag then nil else filter.selectedOptionId,
		selectedOptionId,
		navigation,
		navigationProps.onFilterMenuClosed,
		navigationProps.sendFilterClick,
		if FFlagLuaAppChartsFilterOptionTextTag then filter else nil,
	})

	local topBarHeightSelector = useTopBarHeightSelector()

	local state, setState = React.useBinding(Vector2.new(0, 0))
	local state2, onHeightChanged = React.useBinding(0)
	local state3, setState2
	local state4
	local callback
	if FFlagLuaAppChartsFilterOptionTextTag then
		local setState3
		state4, setState3 = React.useBinding(0)
		callback = React.useCallback(function(scrollingFrame)
			setState3(scrollingFrame.AbsoluteCanvasSize.Y)
		end, {})
	else
		state3, setState2 = React.useBinding(Vector2.new(0, 0))
	end

	local mapped = if FFlagLuaAppChartsFilterOptionTextTag
		then nil
		else state:map(function(vector2: Vector2)
			return vector2.X
		end)

	local size = React.joinBindings({
		state,
		state2,
		if FFlagLuaAppChartsFilterOptionTextTag then state4 else state3,
	}):map(function(list): UDim2
		local y = list[1].Y
		local item = list[2]
		local v = if FFlagLuaAppChartsFilterOptionTextTag then list[3] else list[3].Y

		local difference = y - 84 - 25 - topBarHeightSelector

		local yOffset = math.min(item + v, difference)

		return UDim2.new(1, 0, 0, yOffset)
	end)

	local stateSize = state2:map(function(value: number)
		return UDim2.new(1, 0, 1, -value)
	end)

	local ref2 = React.useRef(nil)

	local callback2 = React.useCallback(function(guiObject)
		local current = ref2.current

		if current then
			local y = guiObject.AbsoluteSize.Y
			current.AutomaticSize = Enum.AutomaticSize.None
			current.Size = UDim2.new(1, 0, 0, y)
		end
	end, {})

	local ref3 = React.useRef(Signal.new())

	local onCloseButtonActivated = React.useCallback(function()
		ref3.current:fire()
	end, {})

	local onSelectedOptionChanged = React.useCallback(function(p: string)
		setSelectedOptionId(p)
	end, {})

	local applyEnabled = selectedOptionId ~= filter.selectedOptionId

	local onApply = React.useCallback(function()
		navigationProps.onFilterApplied(filter.filterType, selectedOptionId)
		ref.current = true
		onCloseButtonActivated()
		navigationProps.sendFilterClick(
			FilterClickButtonName.Apply,
			selectedOptionId,
			filter.selectedOptionId,
			if FFlagLuaAppChartsFilterOptionTextTag then getOptionContextTag(filter, selectedOptionId) else nil,
			if FFlagLuaAppChartsFilterOptionTextTag then getOptionContextTag(filter, filter.selectedOptionId) else nil,
			true
		)
	end, {
		if FFlagLuaAppChartsFilterOptionTextTag then nil else filter.filterType,
		if FFlagLuaAppChartsFilterOptionTextTag then nil else filter.selectedOptionId,
		selectedOptionId,
		navigationProps.onFilterApplied,
		onCloseButtonActivated,
		navigationProps.sendFilterClick,
		if FFlagLuaAppChartsFilterOptionTextTag then filter else nil,
	})

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		[React.Change.AbsoluteSize] = function(guiObject)
			setState(guiObject.AbsoluteSize)
		end,
	}, {
		PeekView = React.createElement(peekView, {
			briefViewContentHeight = UDim.new(0, 0),
			contentFrameRef = ref2,
			closeSignal = ref3.current,
			hasScrim = true,
			mountAsFullView = true,
			returnToFullView = true,
			showDraggerInClosedState = false,
			thumbstickScrollEnabled = true,
			viewStateChanged = viewStateChanged,
			bottomDockedContainerHeight = 84,
			bottomDockedContainerContent = React.createElement(FilterMenuActionBar, {
				Size = UDim2.new(1, 0, 0, 84),
				applyEnabled = applyEnabled,
				onApply = onApply,
			}),
		}, {
			Content = React.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = size,
				[React.Change.AbsoluteSize] = callback2,
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				Header = React.createElement(FilterMenuHeader, {
					LayoutOrder = 1,
					title = filter.filterDisplayName,
					onCloseButtonActivated = onCloseButtonActivated,
					onHeightChanged = onHeightChanged,
				}),
				Options = React.createElement(FilterMenuOptions, {
					LayoutOrder = 2,
					Size = stateSize,
					containerMaxWidthBinding = if FFlagLuaAppChartsFilterOptionTextTag then nil else mapped,

					options = filter.filterOptions,
					selectedOptionId = selectedOptionId,
					onSelectedOptionChanged = onSelectedOptionChanged,
					onCanvasSizeChanged = if FFlagLuaAppChartsFilterOptionTextTag then callback else setState2,
				}),
			}),
		}),
	})
end

return FilterMenuPeekView