local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useTokens = Foundation.Hooks.useTokens

local FilterClickButtonName = require(GameFilters.Analytics.FilterClickButtonName)
local FilterMenuActionBar = require(GameFilters.Components.Menu.FilterMenuActionBar)
local FilterMenuHeader = require(GameFilters.Components.Menu.FilterMenuHeader)
local FilterMenuOptions = require(GameFilters.Components.Menu.FilterMenuOptions)
local getOptionContextTag = require(GameFilters.Analytics.getOptionContextTag)

local FFlagLuaAppChartsFilterOptionTextTag = require(parent.SharedFlags).FFlagLuaAppChartsFilterOptionTextTag
local x = if FFlagLuaAppChartsFilterOptionTextTag then nil else 10000

local function applyTokenScaling(p: number, tokens) -- 2 equivalent calls inferred from this helper
	local scale = tokens.Config.UI.Scale
	return p * scale
end

local function FilterMenuDropdown(props)
	local tokens = useTokens()
	local dispatch = useDispatch()
	local x2 = applyTokenScaling(260, tokens) -- inferred equivalent call
	local yOffset = applyTokenScaling(84, tokens) -- inferred equivalent call
	local selectedOptionId, setSelectedOptionId = React.useState(props.filter.selectedOptionId)

	local scrim = tokens.Color.Common.Scrim
	local surface_100 = tokens.Color.Surface.Surface_100
	local border = tokens.Color.ActionStandard.Border
	local udim, vector2

	if props.openPosition then
		udim = UDim2.fromOffset(props.openPosition.X, props.openPosition.Y)
		vector2 = Vector2.new(0, 0)
	else
		udim = UDim2.fromScale(0.5, 0.5)
		vector2 = Vector2.new(0.5, 0.5)
	end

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
		state3, setState2 = React.useBinding(Vector2.new(x, 0))
	end

	local maxSize = state:map(function(vector: Vector2): Vector2
		local x, y

		if props.openPosition then
			x = math.max(vector.X - props.openPosition.X - 24, x2)
			y = math.max(vector.Y - props.openPosition.Y - 24, 0)
		else
			x = vector.X - 48
			y = vector.Y - 48
		end

		return Vector2.new(x, y)
	end)

	local mapped = if FFlagLuaAppChartsFilterOptionTextTag
		then nil
		else maxSize:map(function(vector2: Vector2)
			return vector2.X
		end)

	local size = React.joinBindings({
		state2,
		if FFlagLuaAppChartsFilterOptionTextTag then state4 else state3,
	}):map(function(list): UDim2
		local item = list[1]
		if FFlagLuaAppChartsFilterOptionTextTag then
			local item2 = list[2]

			return UDim2.fromOffset(0, item + item2 + yOffset)
		end
		local item2 = list[2]

		return UDim2.fromOffset(item2.X, item + item2.Y + yOffset)
	end)

	local stateSize = state2:map(function(value: number)
		return UDim2.new(if FFlagLuaAppChartsFilterOptionTextTag then 0 else 1, 0, 1, -value - yOffset)
	end)

	local onCloseButtonActivated = React.useCallback(function()
		dispatch(props.closeCentralOverlayThunk())
		props.onFilterMenuClosed()
		props.sendFilterClick(
			FilterClickButtonName.CloseDropdown,
			props.filter.selectedOptionId,
			selectedOptionId,
			if FFlagLuaAppChartsFilterOptionTextTag then getOptionContextTag(
				props.filter,
				props.filter.selectedOptionId
			) else nil,
			if FFlagLuaAppChartsFilterOptionTextTag then getOptionContextTag(props.filter, selectedOptionId) else nil,
			true
		)
	end, {
		props.filter,
		selectedOptionId,
		props.closeCentralOverlayThunk,
		props.onFilterMenuClosed,
		props.sendFilterClick,
	})

	local applyEnabled = selectedOptionId ~= props.filter.selectedOptionId

	local onApply = React.useCallback(function()
		props.onFilterApplied(props.filter.filterType, selectedOptionId)
		dispatch(props.closeCentralOverlayThunk())
		props.onFilterMenuClosed()
		props.sendFilterClick(
			FilterClickButtonName.Apply,
			selectedOptionId,
			props.filter.selectedOptionId,
			if FFlagLuaAppChartsFilterOptionTextTag then getOptionContextTag(props.filter, selectedOptionId) else nil,
			if FFlagLuaAppChartsFilterOptionTextTag then getOptionContextTag(
				props.filter,
				props.filter.selectedOptionId
			) else nil,
			true
		)
	end, {
		props.filter,
		selectedOptionId,
		props.onFilterApplied,
		props.closeCentralOverlayThunk,
		props.onFilterMenuClosed,
		props.sendFilterClick,
	})

	return React.createElement("TextButton", {
		BackgroundColor3 = scrim.Color3,
		BackgroundTransparency = scrim.Transparency,
		Size = UDim2.fromScale(1, 1),
		ClipsDescendants = false,
		Text = "",
		AutoButtonColor = false,
		[React.Event.Activated] = onCloseButtonActivated,
		[React.Change.AbsoluteSize] = function(guiObject)
			setState(guiObject.AbsoluteSize)
		end,
		Selectable = false,
	}, {
		Dropdown = React.createElement("TextButton", {
			BackgroundColor3 = surface_100.Color3,
			BackgroundTransparency = surface_100.Transparency,
			BorderColor3 = border.Color3,
			ClipsDescendants = true,
			Text = "",
			AutoButtonColor = false,
			Position = udim,
			AnchorPoint = vector2,
			Size = size,
			AutomaticSize = if FFlagLuaAppChartsFilterOptionTextTag then Enum.AutomaticSize.X else nil,
			Selectable = false,
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, tokens.Radius.Medium),
			}),
			SizeConstraint = React.createElement("UISizeConstraint", {
				MinSize = Vector2.new(x2, 0),
				MaxSize = maxSize,
			}),
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalFlex = if FFlagLuaAppChartsFilterOptionTextTag then Enum.UIFlexAlignment.Fill else nil,
			}),
			Header = React.createElement(FilterMenuHeader, {
				LayoutOrder = 1,
				title = props.filter.filterDisplayName,
				onCloseButtonActivated = onCloseButtonActivated,
				onHeightChanged = onHeightChanged,
			}),
			Options = React.createElement(FilterMenuOptions, {
				LayoutOrder = 2,
				Size = stateSize,
				containerMaxWidthBinding = if FFlagLuaAppChartsFilterOptionTextTag then nil else mapped,

				options = props.filter.filterOptions,
				selectedOptionId = selectedOptionId,
				onSelectedOptionChanged = setSelectedOptionId,
				onCanvasSizeChanged = if FFlagLuaAppChartsFilterOptionTextTag then callback else setState2,
			}),

			ActionBar = React.createElement(FilterMenuActionBar, {
				LayoutOrder = 3,
				Size = UDim2.new(if FFlagLuaAppChartsFilterOptionTextTag then 0 else 1, 0, 0, yOffset),
				applyEnabled = applyEnabled,
				onApply = onApply,
			}),
		}),
	})
end

return FilterMenuDropdown