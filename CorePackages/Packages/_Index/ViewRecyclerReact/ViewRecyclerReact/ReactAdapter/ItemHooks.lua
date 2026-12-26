local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local React = require(ViewRecyclerReact.Parent.React)
local RecyclableViewContext = require(ViewRecyclerReact.ReactAdapter.Private.RecyclableViewContext)
local Signals = require(ViewRecyclerReact.Parent.Signals)

local ItemHooks = {}

local function initialize(initialState) -- 6 equivalent calls inferred from this helper
	return if type(initialState) == "function" then initialState() else initialState
end

local function useRecyclableViewContext() -- 5 equivalent calls inferred from this helper
	local recyclableView = React.useContext(RecyclableViewContext)
	assert(type(recyclableView) == "table", "Recycling hooks must be called within a Recyclable view")
	return recyclableView
end

function ItemHooks.useRecyclingItem()
	return useRecyclableViewContext().itemSignal -- inferred equivalent call
end

function ItemHooks.useRecyclingAssignment()
	return useRecyclableViewContext().assignmentSignal -- inferred equivalent call
end

function ItemHooks.useRecyclingIndex()
	return useRecyclableViewContext().indexSignal -- inferred equivalent call
end

local function sameValues(values, values2): boolean -- 5 equivalent calls inferred from this helper
	if #values ~= #values2 then
		return false
	end
	for k, value in values2 do
		if values[k] ~= value then
			return false
		end
	end
	return true
end

local useRecyclingDependencies, readValues, useRecyclingToken
if FFlagViewRecyclerReact084 then
	function useRecyclingDependencies(options)
		local result = table.create(#(options or {}) + 1)
		result[1] = useRecyclableViewContext().itemKeySignal -- inferred equivalent call
		if options ~= nil then
			for _, option in options do
				table.insert(result, option)
			end
		end
		return result
	end

	function readValues(recyclingDependencies, p)
		local values = table.create(#recyclingDependencies)
		for k, recyclingDependency in recyclingDependencies do
			values[k] = recyclingDependency(p)
		end
		return values
	end
else
	function useRecyclingToken(options)
		local itemKeySignal = useRecyclableViewContext().itemKeySignal -- inferred equivalent call
		local list = table.create(#(options or {}) + 1)
		list[1] = itemKeySignal
		if options ~= nil then
			for _, option in options do
				table.insert(list, option)
			end
		end

		local values = table.create(#list)
		for k, item in list do
			values[k] = item(false)
		end
		local state, setState = React.useState(function()
			return {
				token = {},
				values = values,
			}
		end)
		if not sameValues(state.values, values) then -- inferred equivalent call
			state = {
				token = {},
				values = values,
			}
			setState(state)
		end

		React.useLayoutEffect(function()
			return Signals.createEffect(function(p)
				local values = table.create(#list)
				for k, item in list do
					values[k] = item(p)
				end
				setState(function(p)
					if sameValues(p.values, values) then -- inferred equivalent call
						return p
					end
					return {
						token = {},
						values = values,
					}
				end)
			end)
		end, list)

		return state.token
	end
end

function ItemHooks.useRecyclingState(initialState, options, callback)
	local recyclingDependencies, values, token
	if FFlagViewRecyclerReact084 then
		recyclingDependencies = useRecyclingDependencies(options)
		values = readValues(recyclingDependencies, false)
	else
		token = useRecyclingToken(options)
	end
	local state, setState = React.useState(function()
		return {
			token = if FFlagViewRecyclerReact084 then {} else token,
			values = if FFlagViewRecyclerReact084 then values else nil,
			value = initialize(initialState), -- inferred equivalent call
		}
	end)

	if if FFlagViewRecyclerReact084 then not sameValues(state.values, values) else state.token ~= token then -- inferred equivalent call
		state = {
			token = if FFlagViewRecyclerReact084 then {} else token,
			values = if FFlagViewRecyclerReact084 then values else nil,
			value = initialize(initialState), -- inferred equivalent call
		}
		setState(state)
	end

	local ref
	if FFlagViewRecyclerReact084 then
		ref = React.useRef({ initialState = initialState, resetCallback = callback })
		React.useLayoutEffect(function()
			ref.current = { initialState = initialState, resetCallback = callback }
		end)
		React.useLayoutEffect(function()
			return Signals.createEffect(function(p)
				local values = readValues(recyclingDependencies, p)
				setState(function(p)
					if sameValues(p.values, values) then -- inferred equivalent call
						return p
					end
					return {
						token = {},
						values = values,
						value = initialize(ref.current.initialState), -- inferred equivalent call
					}
				end)
			end)
		end, recyclingDependencies)

		token = state.token
	end
	local ref2 = React.useRef(false)

	local ref3
	if not FFlagViewRecyclerReact084 then
		ref3 = React.useRef(callback)
	end
	React.useLayoutEffect(function()
		if FFlagViewRecyclerReact084 then
			if ref2.current then
				local resetCallback = ref.current.resetCallback
				if resetCallback ~= nil then
					resetCallback()
				end
			else
				ref2.current = true
			end
		else
			ref3.current = callback
		end
	end, { if FFlagViewRecyclerReact084 then token else callback })

	local v
	if not FFlagViewRecyclerReact084 then
		React.useLayoutEffect(function()
			if ref2.current then
				local current = ref3.current
				if current ~= nil then
					current()
				end
			else
				ref2.current = true
			end
		end, { token })

		v = token
	end

	local callback2 = React.useCallback(function(callback)
		setState(function(data)
			if data.token ~= (if FFlagViewRecyclerReact084 then token else v) then
				return data
			end
			local value = if type(callback) == "function" then callback(data.value) else callback
			return {
				token = data.token,
				values = if FFlagViewRecyclerReact084 then data.values else nil,
				value = value,
			}
		end)
	end, { if FFlagViewRecyclerReact084 then token else v })
	return state.value, callback2
end

function ItemHooks.useRecyclingSignal(initialState, options, resetCallback)
	local recyclingDependencies, committedToken
	if FFlagViewRecyclerReact084 then
		recyclingDependencies = useRecyclingDependencies(options)
	else
		committedToken = useRecyclingToken(options)
	end
	local result = React.useState(function()
		local signal, setter = Signals.createSignal(initialize(initialState)) -- inferred equivalent call
		return {
			getter = signal,
			setter = setter,
			values = if FFlagViewRecyclerReact084 then readValues(recyclingDependencies, false) else nil,
			unmounted = if FFlagViewRecyclerReact084 then false else nil,

			committedToken = if FFlagViewRecyclerReact084 then nil else committedToken,
		}
	end)

	local committedToken2
	if FFlagViewRecyclerReact084 then
		local ref = React.useRef({ initialState = initialState, resetCallback = resetCallback })
		React.useLayoutEffect(function()
			ref.current = { initialState = initialState, resetCallback = resetCallback }
		end)
		React.useLayoutEffect(function()
			result.unmounted = false
			return function()
				result.unmounted = true
			end
		end, { result })
		React.useLayoutEffect(function()
			return Signals.createEffect(function(p)
				local values = readValues(recyclingDependencies, p)
				if sameValues(result.values, values) then -- inferred equivalent call
					return
				end
				result.values = values
				result.setter(initialize(ref.current.initialState)) -- inferred equivalent call
				local resetCallback = ref.current.resetCallback
				if resetCallback ~= nil then
					resetCallback()
				end
			end)
		end, recyclingDependencies)
	else
		local ref = React.useRef(false)
		React.useLayoutEffect(function()
			if ref.current then
				result.committedToken = committedToken
				result.setter(initialize(initialState)) -- inferred equivalent call
				if resetCallback ~= nil then
					resetCallback()
				end
			else
				ref.current = true
			end
		end, { committedToken })

		committedToken2 = committedToken
	end

	local callback = React.useCallback(function(p)
		if if FFlagViewRecyclerReact084 then not result.unmounted else result.committedToken == committedToken2 then
			result.setter(p)
		end
	end, if FFlagViewRecyclerReact084 then { result } else { committedToken2, result })
	return result.getter, callback
end

return table.freeze(ItemHooks)