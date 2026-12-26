local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local Foundation = require(parent.Foundation)
local IconPosition = Foundation.Enums.IconPosition
local ImpressionsTagUtility = require(parent.Impressions).ImpressionsTagUtility
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local Chip = Foundation.Chip
local React = require(parent.React)

local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useTokens = Foundation.Hooks.useTokens

local FilterClickButtonName = require(GameFilters.Analytics.FilterClickButtonName)
local FilterMenuDropdown = require(GameFilters.Components.Menu.FilterMenuDropdown)
local OpenFilterMenuPeekView = require(GameFilters.OpenFilterMenuPeekView)
local shouldUsePeekView = require(GameFilters.Components.Menu.shouldUsePeekView)
local getOptionContextTag = require(GameFilters.Analytics.getOptionContextTag)

local FFlagLuaAppChartsFilterOptionTextTag = require(parent.SharedFlags).FFlagLuaAppChartsFilterOptionTextTag
local FilterCallbackTypes = require(GameFilters.FilterCallbackTypes)

local function fn(props)
	local state, setState = React.useState(false)

	local ref = React.useRef(nil)

	local dispatch = useDispatch()
	local tokens = useTokens()

	local result = React.useMemo(function(): boolean
		if props.filter.inactiveOptionIds == nil or props.filter.selectedOptionId == nil then
			return false
		end

		return not props.filter.inactiveOptionIds[props.filter.selectedOptionId]
	end, { props.filter.selectedOptionId, props.filter.inactiveOptionIds })

	local isChecked = result or state
	React.useEffect(function()
		local absoluteSizeChangedConnection

		if ref.current then
			absoluteSizeChangedConnection = ref.current:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				props.onAbsoluteSizeChanged(ref.current)
			end)
		end

		return function()
			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
			end
		end
	end, { props.onAbsoluteSizeChanged })

	React.useEffect(function()
		ImpressionsTagUtility.AddTag(ref, props.impressionsTag, props.index)

		return function()
			ImpressionsTagUtility.RemoveTag(ref, props.impressionsTag, props.index)
		end
	end, { props.impressionsTag, props.index })

	local sendFilterClick = React.useCallback(
		function(p: string, p2: string, p3: string?, p4: string?, p5: string?, flag: boolean?)
			props.sendFilterClick(
				p,
				props.filter.filterId,
				p2,
				p3,
				p4,
				p5,
				flag
			)
		end,
		{ props.sendFilterClick, props.filter.filterId }
	)

	local result2 = shouldUsePeekView()
	local onFilterMenuClosed = React.useCallback(function()
		setState(false)
	end, {})

	local onActivated = React.useCallback(function()
		local optionContextTag
		if FFlagLuaAppChartsFilterOptionTextTag then
			optionContextTag = getOptionContextTag(props.filter, props.filter.selectedOptionId)
		end

		if result2 then
			dispatch(OpenFilterMenuPeekView(props.filter, props.onFilterApplied, onFilterMenuClosed, sendFilterClick))

			sendFilterClick(
				FilterClickButtonName.OpenPeekView,
				props.filter.selectedOptionId,
				nil,
				if FFlagLuaAppChartsFilterOptionTextTag then optionContextTag else nil,
				nil,
				isChecked
			)
		else
			local vector2
			if ref.current then
				vector2 = Vector2.new(
					ref.current.AbsolutePosition.X,
					ref.current.AbsolutePosition.Y + ref.current.AbsoluteSize.Y + tokens.Gap.Small
				)
			end

			local v = {
				openPosition = vector2,
				filter = props.filter,
				onFilterApplied = props.onFilterApplied,
				onFilterMenuClosed = onFilterMenuClosed,
				sendFilterClick = sendFilterClick,
			}
			dispatch(setCentralOverlay(CentralOverlayType.GameFilterMenuDropdown, v))

			sendFilterClick(
				FilterClickButtonName.OpenDropdown,
				props.filter.selectedOptionId,
				nil,
				if FFlagLuaAppChartsFilterOptionTextTag then optionContextTag else nil,
				nil,
				isChecked
			)
		end
		setState(true)
	end, {
		props.filter,
		props.onFilterApplied,
		onFilterMenuClosed,
		sendFilterClick,
		result2,
		isChecked,
	})

	return React.createElement(Chip, {
		icon = {
			name = "icons/actions/truncationExpand_small",
			position = IconPosition.Right,
		},
		text = props.filter.selectedOptionDisplayName,
		isChecked = isChecked,
		onActivated = onActivated,
		ref = ref,
	})
end

return React.memo(fn)