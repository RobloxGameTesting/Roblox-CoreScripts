local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local Foundation = require(parent.Foundation)
local useScaledValue = Foundation.Hooks.useScaledValue
local useTokens = Foundation.Hooks.useTokens

local GetScrollingFrameStore = require(PeopleReactView.Stores.GetScrollingFrameStore)

local useCardLayoutValues = require(PeopleReactView.Hooks.useCardLayoutValues)
local useGetPeopleService = require(PeopleReactView.Hooks.useGetPeopleService)
local resolveMinimumCardWidth = require(PeopleReactView.Utils.resolveMinimumCardWidth)

local PersonCard = require(PeopleReactView.Components.Card.PersonCard)
local VirtualizedGrid = require(PeopleReactView.Components.Common.VirtualizedGrid)

local Constants = require(PeopleReactView.Constants)

local SharedFlags = require(parent.SharedFlags)
local FFlagSideSheetOpenPeoplePage = SharedFlags.FFlagSideSheetOpenPeoplePage
local FFlagDeferPeoplePageContentsBesideSideSheet = SharedFlags.FFlagDeferPeoplePageContentsBesideSideSheet

local defineFastInt = game:DefineFastInt("MaxNumUniversesExposedToCardTooltip", 3)

local flag = false

local function PeopleCards(props)
	local tokens = useTokens()
	local medium = tokens.Gap.Medium

	local scaledValue = useScaledValue(Constants.PEOPLEPAGE.PEOPLE_CARDS.MINIMUM_CARD_WIDTH)

	local v = if FFlagDeferPeoplePageContentsBesideSideSheet and FFlagSideSheetOpenPeoplePage
		then resolveMinimumCardWidth(props.minimumCardWidth, scaledValue, tokens.Config.UI.Scale)
		elseif FFlagSideSheetOpenPeoplePage and props.minimumCardWidth
		then props.minimumCardWidth * tokens.Config.UI.Scale
		else scaledValue

	local state
	local callback
	if FFlagSideSheetOpenPeoplePage then
		local setState
		state, setState = React.useState(false)

		callback = React.useCallback(function(x: number)
			setState(x < scaledValue)
		end, { scaledValue })
	end

	local cardLayoutValues, itemHeight, numColumns, fn = useCardLayoutValues()

	local state2, setState = React.useState(false)

	local PeopleListStore = useGetPeopleService("PeopleListStore")

	local signalState = SignalsReact.useSignalState(PeopleListStore.people)

	local showTooltip = React.useMemo(function(): boolean
		if state2 or flag or not props.getUniversesExposedTo or not props.addUniverseToExposureList then
			return false
		end

		local universesExposedTo = props.getUniversesExposedTo(Constants.PEOPLEPAGE.CARD_TOOLTIP.UNIVERSES_EXPOSED_TO_CARD_TOOLTIP)
		local count = 0
		for _, v in universesExposedTo do
			if v == game.GameId then
				return false
			end
			count += 1
		end

		if count >= defineFastInt then
			return false
		end

		props.addUniverseToExposureList(
			Constants.PEOPLEPAGE.CARD_TOOLTIP.UNIVERSES_EXPOSED_TO_CARD_TOOLTIP,
			game.GameId
		)
		return true
	end, { state2, props.getUniversesExposedTo, props.addUniverseToExposureList })

	local onDismissTooltip = React.useCallback(function()
		flag = true
		setState(true)
	end, {})

	React.useEffect(function()
		return function()
			onDismissTooltip()
		end
	end, {})

	local onContainerWidthChanged = React.useCallback(
		function(p: number)
			local result = fn(v, p, medium)
			if FFlagSideSheetOpenPeoplePage then
				callback(result)
			end
		end,
		if FFlagSideSheetOpenPeoplePage then { fn, callback, v, medium } else { v, medium }
	)

	local getElement = React.useCallback(function(key: number)
		local person = if key > 0 and key <= #signalState then signalState[key] else nil

		if not person then
			return nil
		end

		return React.createElement(PersonCard, {
			width = cardLayoutValues,
			person = person,
			showTooltip = showTooltip,
			onDismissTooltip = onDismissTooltip,
			isCompactCardLayout = state,
		})
	end, { signalState, showTooltip, onDismissTooltip, state })

	return (React.createElement(VirtualizedGrid, {
		scrollingFrameStore = props.scrollingFrameStore,
		itemWidth = cardLayoutValues,
		itemHeight = itemHeight,
		numColumns = numColumns,
		gapSize = medium,
		numItems = #signalState,
		layoutOrder = props.LayoutOrder,
		onContainerWidthChanged = onContainerWidthChanged,
		getElement = getElement,
	}))
end

return React.memo(PeopleCards)