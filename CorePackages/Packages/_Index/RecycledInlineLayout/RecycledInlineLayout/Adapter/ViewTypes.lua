local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local ViewRecyclerReact = require(parent.ViewRecyclerReact)

local ReportSizeContext = require(RecycledInlineLayout.Adapter.ReportSizeContext)
local Reactive = require(RecycledInlineLayout.Utils.Reactive)
local Types = require(RecycledInlineLayout.Types)
local pools = require(RecycledInlineLayout.Definitions.pools)
local useTestId = require(RecycledInlineLayout.Utils.useTestId)

local set = {}

local function warnStateBinding(kind: string, p: string) -- 1 equivalent call inferred from this helper
	local text = `{kind}.{p}`
	if not set[text] then
		set[text] = true
		warn(
			`RecycledInlineLayout: {text} is delivered as state, which doesn't follow a Binding; pass a plain value or a Signal`
		)
	end
end

local function readState(callback, p) -- 2 equivalent calls inferred from this helper
	if Reactive.isBinding(callback) then
		return callback:getValue()
	elseif Reactive.isSignal(callback) then
		return callback(p)
	end
	return callback
end

local function sameState(p, data): boolean
	if p.specs ~= data.specs then
		return false
	end

	for k, spec in p.specs do
		if
			spec.delivery == "state"
			and not spec.equals(readState(p.props[k], false), readState(data.props[k], false)) -- inferred equivalent call
		then
			return false
		end
	end
	return true
end

local function createWiring(flag: boolean, items)
	local viewProps = {}
	local dict = {}
	local valuesByKey = {}
	local raws = {}
	local setSpanState
	local reportSize
	local v
	local currentVector2

	local function bindingFor(key: string) -- 4 equivalent calls inferred from this helper
		if dict[key] == nil then
			local binding, v = React.createBinding(nil)
			viewProps[key] = binding
			dict[key] = v
		end
		return dict[key]
	end

	local function callbackFor(key: string) -- 2 equivalent calls inferred from this helper
		if viewProps[key] == nil then
			viewProps[key] = function(...)
				local raw = raws[key]
				if raw ~= nil then
					return raw(...)
				end
				return nil
			end
		end
	end

	if items ~= nil then
		for k, item in items do
			if item.delivery == "binding" then
				bindingFor(k) -- inferred equivalent call
			elseif item.delivery == "callback" then
				callbackFor(k) -- inferred equivalent call
			end
		end
	end

	local function forward(key: string, raw, callback, subscribed: boolean)
		local value = valuesByKey[key]
		if value ~= nil and value.raw == raw and (value.subscribed or not subscribed) then
			return
		end
		if value ~= nil and value.disconnect ~= nil then
			value.disconnect()
		end
		local disconnect
		if Reactive.isBinding(raw) then
			callback(raw:getValue())
			if subscribed then
				disconnect = React.__subscribeToBinding(raw, callback)
			end
		elseif Reactive.isSignal(raw) then
			if subscribed then
				disconnect = Signals.createEffect(function(p)
					callback(raw(p))
				end)
			else
				callback(raw(false))
			end
		else
			callback(raw)
		end
		valuesByKey[key] = { raw = raw, disconnect = disconnect, subscribed = subscribed }
	end

	local reporter = if flag
		then function(vector2: Vector2)
			currentVector2 = vector2
			if reportSize ~= nil then
				reportSize(vector2)
			end
		end
		else nil

	local function assign(data, subscribed: boolean)
		local v2 = v
		v = data
		reportSize = data.reportSize
		for k, spec in data.specs do
			local raw = data.props[k]
			if spec.delivery == "binding" then
				forward(k, raw, bindingFor(k), subscribed) -- inferred equivalent call
			elseif spec.delivery == "callback" then
				raws[k] = raw
				callbackFor(k) -- inferred equivalent call
			end
		end
		if items ~= nil then
			for k, item in items do
				if data.specs[k] == nil then
					if item.delivery == "binding" then
						forward(k, nil, bindingFor(k), subscribed) -- inferred equivalent call
					elseif item.delivery == "callback" then
						raws[k] = nil
					end
				end
			end
		end
		if data.rows ~= nil then
			forward("rows", data.rows, bindingFor("rows"), subscribed) -- inferred equivalent call
		end

		if
			data.reportSize ~= nil
			and currentVector2 ~= nil
			and v2 ~= nil
			and v2.reportSize ~= data.reportSize
			and sameState(v2, data)
		then
			data.reportSize(currentVector2)
		end
		local spanState = data.spanState
		if spanState ~= nil then
			local spanState2 = viewProps.spanState
			if spanState2 == nil then
				spanState2 = {}
				viewProps.spanState = spanState2
			end
			for k, raw in spanState do
				local text = `spanState.{k}`
				local v3 = dict[text]
				if v3 == nil then
					local binding, v4 = React.createBinding(raw(false))
					spanState2[k] = binding
					dict[text] = v4
					v3 = v4
				end
				forward(text, raw, v3, subscribed)
			end
			setSpanState = data.setSpanState
			if viewProps.setSpanState == nil then
				function viewProps.setSpanState(p: string, spanState)
					if setSpanState ~= nil then
						setSpanState(p, spanState)
					end
				end
			end
		end
	end

	local function disconnectAll()
		reportSize = nil
		if dict.testId ~= nil then
			dict.testId(nil)
		end
		for _, value in valuesByKey do
			if value.disconnect ~= nil then
				value.disconnect()
			end
		end
		table.clear(valuesByKey)
	end

	return {
		viewProps = viewProps,
		assign = assign,
		disconnectAll = disconnectAll,
		getReporter = function()
			return reporter
		end,
	}
end

local function isState(specs, key: string): boolean -- 2 equivalent calls inferred from this helper
	local spec = specs[key]
	return spec ~= nil and spec.delivery == "state"
end

local function stateEquals(a, b): boolean
	if a == nil or b == nil or a.values.rowCapacity ~= b.values.rowCapacity then
		return false
	end
	for k, spec in a.specs do
		if spec.delivery == "state" and (not isState(b.specs, k) or not spec.equals(a.values[k], b.values[k])) then -- inferred equivalent call
			return false
		end
	end
	for k, spec in b.specs do
		if spec.delivery == "state" and not isState(a.specs, k) then -- inferred equivalent call
			return false
		end
	end
	return true
end

local function createViewType(view, flag: boolean, items) -- 2 equivalent calls inferred from this helper
	local isString = typeof(view) == "string"

	local function RecycledViewHost(props)
		local itemSignal = props.itemSignal
		local result = React.useState(function()
			local wiring = createWiring(flag, items)

			wiring.assign(itemSignal(false), false)
			return wiring
		end)

		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				local itemSignal2 = itemSignal(p)
				local values = {}
				for k, spec in itemSignal2.specs do
					if spec.delivery == "state" then
						local callback = itemSignal2.props[k]
						if spec.layout == "none" and Reactive.isBinding(callback) then
							warnStateBinding(itemSignal2.kind, k) -- inferred equivalent call
						end
						values[k] = readState(callback, p) -- inferred equivalent call
					end
				end
				values.rowCapacity = itemSignal2.rowCapacity
				return { specs = itemSignal2.specs, values = values }
			end, stateEquals)
		end, { itemSignal })
		local signalState = SignalsReact.useSignalState(computed)

		local recyclingAssignment = ViewRecyclerReact.useRecyclingAssignment()
		React.useLayoutEffect(function()
			local effect = Signals.createEffect(function(p)
				if recyclingAssignment(p) == nil then
					result.disconnectAll()
				else
					result.assign(itemSignal(p), true)
				end
			end)
			return function()
				effect()
				result.disconnectAll()
			end
		end, { itemSignal, recyclingAssignment })

		React.useLayoutEffect(function()
			local itemSignal2 = itemSignal(false)
			if itemSignal2.diagnostics ~= nil then
				itemSignal2.diagnostics({ type = "viewRender", kind = itemSignal2.kind, key = itemSignal2.key })
			end
		end)

		local clone = table.clone(result.viewProps)
		for k, value in signalState.values do
			clone[k] = value
		end
		local ref = React.useRef(nil)
		if isString then
			useTestId(clone.testId, { ref })
			clone.testId = nil
			clone.ref = ref
		end
		return React.createElement(ReportSizeContext.Provider, {
			value = result.getReporter() or false,
		}, {
			View = React.createElement(view, clone),
		})
	end

	return ViewRecyclerReact.createRecyclableView(RecycledViewHost)
end

local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })

local function getViewType(data)
	local key = if data.pool ~= nil then data.pool else data
	local viewType = object[key]
	if viewType == nil then
		local pool = if data.pool ~= nil then pools.get(data.pool) else nil
		if pool ~= nil then
			viewType = createViewType(pool.view, pool.atomic, pool.specs) -- inferred equivalent call
			object2[viewType] = table.concat(pool.names, "+")
		else
			viewType = createViewType(data.view, data.measure ~= nil and data.split == nil) -- inferred equivalent call
			object2[viewType] = data.name
		end
		object[key] = viewType
	end
	return viewType
end

return {
	getViewType = getViewType,
	getName = function(key)
		return object2[key]
	end,
}