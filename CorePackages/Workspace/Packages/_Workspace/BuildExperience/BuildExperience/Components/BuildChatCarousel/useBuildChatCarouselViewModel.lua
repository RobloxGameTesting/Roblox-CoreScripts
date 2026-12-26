local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local BuildChatCarouselTypes = require(script.Parent.BuildChatCarouselTypes)
local buildChatCarouselSnap = require(script.Parent.buildChatCarouselSnap)
local useBuildChatCarouselDrag = require(script.Parent.useBuildChatCarouselDrag)
local FFlagBuildChatCardCarouselTelemetry = require(BuildExperience.Flags.FFlagBuildChatCardCarouselTelemetry)

local useTokens = Foundation.Hooks.useTokens

local options = {
	frequency = 3,
	dampingRatio = 1,
}

local function useBuildChatCarouselViewModel(props)
	local tokens = useTokens()

	local medium = tokens.Gap.Medium
	local len = #props.cards

	local state, setState = React.useState(1)
	local state2, setState2 = React.useState(Vector2.zero)

	local cardSize = state2:Max(Vector2.zero)
	local stripOffset, fn = ReactOtter.useAnimatedBinding(0)
	local ref = React.useRef(0)

	local ref2 = React.useRef(1)
	local ref3 = React.useRef(false)

	local ref4 = React.useRef({
		selectedIndex = 1,

		selectedKey = if props.cards[1] ~= nil then props.cards[1].key else nil,
		selectedKeyIndex = 1,
		cards = props.cards,
		setComposerText = props.setComposerText,
		onSelectedIndexChanged = props.onSelectedIndexChanged,
		cardWidth = cardSize.X,
	})
	ref4.current.cards = props.cards
	ref4.current.setComposerText = props.setComposerText
	ref4.current.onSelectedIndexChanged = props.onSelectedIndexChanged
	ref4.current.cardWidth = cardSize.X

	local callback = React.useCallback(function(p: number)
		local current = ref4.current
		return buildChatCarouselSnap.offsetForIndex(p, current.cardWidth, medium)
	end, { medium })

	local callback2 = React.useCallback(function(p: number, flag: boolean)
		local result = callback(p)
		if flag then
			fn((ReactOtter.instant(result)))
		else
			fn((ReactOtter.spring(result, options)))
		end
	end, { callback, fn })

	local callback3 = React.useCallback(function(p: number, flag: boolean?)
		local current = ref4.current
		local clampedIndex = buildChatCarouselSnap.clampIndex(p, #current.cards)
		callback2(clampedIndex, false)
		if clampedIndex == current.selectedIndex then
			if flag and current.onSelectedIndexChanged ~= nil then
				current.onSelectedIndexChanged(clampedIndex, #current.cards)
			end
			return
		end
		local selectedIndex = if FFlagBuildChatCardCarouselTelemetry then current.selectedIndex else nil
		current.selectedIndex = clampedIndex
		setState(clampedIndex)
		if current.onSelectedIndexChanged ~= nil then
			if selectedIndex ~= nil then
				current.onSelectedIndexChanged(clampedIndex, #current.cards, selectedIndex)
			else
				current.onSelectedIndexChanged(clampedIndex, #current.cards)
			end
		end
		local card = current.cards[clampedIndex]
		current.selectedKey = if card ~= nil then card.key else nil
		current.selectedKeyIndex = clampedIndex
		if card ~= nil and card.onSelected ~= nil then
			card.onSelected(current.setComposerText)
		end
	end, { callback2 })

	React.useEffect(function()
		local current = ref4.current
		local selectedIndex = buildChatCarouselSnap.clampIndex(current.selectedIndex, len)
		if selectedIndex ~= current.selectedIndex then
			current.selectedIndex = selectedIndex
			setState(selectedIndex)
		end
		callback2(selectedIndex, true)
	end, { cardSize.X, len, callback2 })

	React.useEffect(function()
		local current = ref4.current
		if current.onSelectedIndexChanged ~= nil then
			current.onSelectedIndexChanged(current.selectedIndex, len)
		end
	end, { len })

	local card = props.cards[state]
	local selectedKey = if card ~= nil then card.key else nil
	React.useEffect(function()
		local current = ref4.current
		if selectedKey == current.selectedKey then
			return
		end
		local flag = current.selectedKeyIndex == state
		current.selectedKey = selectedKey
		current.selectedKeyIndex = state
		local card = current.cards[state]
		if flag and card ~= nil and card.onSelected ~= nil then
			card.onSelected(current.setComposerText)
		end
	end, { selectedKey, state })

	local onDragInputBegan = useBuildChatCarouselDrag({
		onDragStarted = function()
			local current = ref4.current
			local value = stripOffset:getValue()
			ref.current = value

			if current.cardWidth > 0 then
				ref2.current = buildChatCarouselSnap.nearestIndexForOffset(
					value,
					current.cardWidth + medium,
					#current.cards
				)
			else
				ref2.current = current.selectedIndex
			end
			ref3.current = false

			fn((ReactOtter.instant(value)))
		end,
		onDragChanged = function(x: number)
			local current = ref4.current
			ref3.current = true
			local result = callback(ref2.current)
			local difference = ref.current + x - result

			local result2 = buildChatCarouselSnap.applyEdgeResistance(difference, ref2.current, #current.cards)
			fn((ReactOtter.instant(result + result2)))
		end,
		onDragEnded = function(p: number, p2: number)
			local current = ref4.current

			if not ref3.current then
				callback3(current.selectedIndex)
				return
			end
			local difference = ref.current + p - callback(ref2.current)
			callback3(
				buildChatCarouselSnap.resolveSnapIndex(
					ref2.current,
					difference,
					p2,
					current.cardWidth + medium,
					#current.cards,
					p
				),
				true
			)
		end,
	})

	local onViewportSizeChanged = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize)
	end, {})

	return {
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
		cards = props.cards,
		selectedIndex = state,
		cardSize = cardSize,
		stripOffset = stripOffset,
		onViewportSizeChanged = onViewportSizeChanged,
		onDragInputBegan = onDragInputBegan,
	}
end

return useBuildChatCarouselViewModel