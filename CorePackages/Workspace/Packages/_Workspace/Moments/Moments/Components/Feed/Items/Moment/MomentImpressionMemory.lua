local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local VerticalPager = require(Moments.Components.VerticalPager)

local useSignalState = SignalsReact.useSignalState
local useVerticalPager = VerticalPager.useVerticalPager
local usePagerItem = VerticalPager.usePagerItem

local context = React.createContext(nil)

local function Provider(props)
	local verticalPager = useVerticalPager()
	local item = usePagerItem().item

	local ref = React.useRef({})
	local value = React.useCallback(function(key: string)
		local v = ref.current[key]
		if v == nil then
			v = { current = false }
			ref.current[key] = v
		end
		return v
	end, {})

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return item ~= nil and verticalPager.store.getCurrentItem(p) == item
		end)
	end, { verticalPager, item })
	local signalState = useSignalState(computed)

	React.useEffect(function()
		if signalState then
			return
		end
		for _, v in ref.current do
			v.current = false
		end
	end, { signalState })

	return React.createElement(context.Provider, { value = value }, props.children)
end

local function useImpressionRef(p: string)
	local context2 = React.useContext(context)
	local ref = React.useRef(false)
	return if context2 ~= nil then context2(p) else ref
end

return table.freeze({
	Provider = Provider,
	useImpressionRef = useImpressionRef,
})