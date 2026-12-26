local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Types = require(script.Parent.Types)
local createPagerStore = require(script.Parent.createPagerStore)

local function noop() end

local signal = Signals.createSignal(1)
local signal2 = Signals.createSignal("Idle")
local signal3 = Signals.createSignal(false)

local pagerStore = createPagerStore()

local context = React.createContext({
	store = pagerStore,
	getActiveIndex = signal,
	getScrollState = signal2,
	scrollToIndex = noop,
	next = noop,
	previous = noop,
	removeItem = noop,
	analytics = nil,
})

local context2 = React.createContext({
	index = 0,
	item = nil,
	getIsActive = signal3,
	getIsVisible = signal3,
})

local function useVerticalPager()
	return (React.useContext(context))
end

local function usePagerItem() -- 1 equivalent call inferred from this helper
	return (React.useContext(context2))
end

local function useIsPagerItemActive()
	local pagerItem = usePagerItem() -- inferred equivalent call
	return SignalsReact.useSignalState(pagerItem.getIsActive)
end

return {
	VerticalPagerContext = context,
	PagerItemContext = context2,
	useVerticalPager = useVerticalPager,
	usePagerItem = usePagerItem,
	useIsPagerItemActive = useIsPagerItemActive,
}