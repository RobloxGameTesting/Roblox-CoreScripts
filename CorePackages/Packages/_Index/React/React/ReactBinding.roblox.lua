-- 13 of 13 functions are the same as in React 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent

local ReactGlobals = require(Packages.ReactGlobals)
local LuauPolyfill = require(Packages.LuauPolyfill)
local ReactSymbols = require(Packages.Shared).ReactSymbols

local ReactTypes = require(Packages.Shared)

local Symbol = LuauPolyfill.Symbol
local createSignal = require(script.Parent["createSignal.roblox"])

local enableAllocationTrims = require(Packages.Shared).ReactFeatureFlags.enableAllocationTrims

local BindingImpl = Symbol("BindingImpl")

local BindingInternalApi = {}

local BindingPublicMeta = {
	__index = {
		getValue = function(p)
			return BindingInternalApi.getValue(p)
		end,

		map = function(upstreamBinding, predicate)
			return BindingInternalApi.map(upstreamBinding, predicate)
		end,
	},

	__tostring = function(self): string
		return string.format("RoactBinding(%s)", tostring(self:getValue()))
	end,
}

local baseImplPrototype = {}

function baseImplPrototype.getValue(p)
	return p.value
end

function baseImplPrototype.update(impl, newValue)
	impl.value = newValue
	local fire = impl.fire
	if fire ~= nil then
		fire(newValue)
	end
end

function baseImplPrototype.subscribe(impl, callback)
	local subscribe = impl.subscribeToSignal
	if subscribe == nil then
		local signal, fire = createSignal()
		impl.fire = fire
		subscribe = signal
		impl.subscribeToSignal = subscribe
	end
	return subscribe(callback)
end

local BaseImplMeta = { __index = baseImplPrototype }

function BindingInternalApi.update(binding, newValue)
	if enableAllocationTrims then
		local impl = binding[BindingImpl]
		if getmetatable(impl) == BaseImplMeta then
			return baseImplPrototype.update(impl, newValue)
		end
		return impl.update(newValue)
	end
	return binding[BindingImpl].update(newValue)
end

function BindingInternalApi.subscribe(binding, callback)
	if enableAllocationTrims then
		local impl = binding[BindingImpl]
		if getmetatable(impl) == BaseImplMeta then
			return baseImplPrototype.subscribe(impl, callback)
		end
		return impl.subscribe(callback)
	end
	return binding[BindingImpl].subscribe(callback)
end

function BindingInternalApi.getValue(p)
	return p[BindingImpl]:getValue()
end

function BindingInternalApi.createWithoutUpdater(initialValue, source: string?)
	local impl = setmetatable({ value = initialValue }, BaseImplMeta)

	return setmetatable({
		["$$typeof"] = ReactSymbols.REACT_BINDING_TYPE,
		[BindingImpl] = impl,
		_source = source,
	}, BindingPublicMeta)
end

function BindingInternalApi.create(initialValue)
	if enableAllocationTrims then
		local source
		if ReactGlobals.__DEV__ then
			source = debug.traceback("Binding created at:", 3)
		end
		local binding = BindingInternalApi.createWithoutUpdater(initialValue, source)
		local impl = binding[BindingImpl]

		return binding, function(newValue)
			baseImplPrototype.update(impl, newValue)
		end
	end

	local subscribe, fire = createSignal()
	local impl = {
		value = initialValue,
		subscribe = subscribe,
	}

	function impl.update(value)
		impl.value = value
		fire(value)
	end

	function impl.getValue()
		return impl.value
	end

	local source
	if ReactGlobals.__DEV__ then
		source = debug.traceback("Binding created at:", 3)
	end

	return setmetatable({
		["$$typeof"] = ReactSymbols.REACT_BINDING_TYPE,
		[BindingImpl] = impl,
		_source = source,
	}, BindingPublicMeta), impl.update
end

function BindingInternalApi.map(upstreamBinding, predicate)
	if ReactGlobals.__DEV__ then
		assert(
			typeof(upstreamBinding) == "table" and upstreamBinding["$$typeof"] == ReactSymbols.REACT_BINDING_TYPE,
			"Expected `self` to be a binding"
		)

		assert(typeof(predicate) == "function", "Expected arg #1 to be a function")
	end

	local impl = {}

	function impl.subscribe(callback)
		return BindingInternalApi.subscribe(upstreamBinding, function(p)
			callback(predicate(p))
		end)
	end

	function impl.update(_)
		error("Bindings created by Binding:map(fn) cannot be updated directly", 2)
	end

	function impl.getValue()
		return predicate(upstreamBinding:getValue())
	end

	local source
	if ReactGlobals.__DEV__ then
		source = debug.traceback("Mapped binding created at:", 3)
	end

	return setmetatable({
		["$$typeof"] = ReactSymbols.REACT_BINDING_TYPE,
		[BindingImpl] = impl,
		_source = source,
	}, BindingPublicMeta)
end

function BindingInternalApi.join(upstreamBindings)
	if ReactGlobals.__DEV__ then
		assert(typeof(upstreamBindings) == "table", "Expected arg #1 to be of type table")

		for key, value in upstreamBindings do
			if typeof(value) ~= "table" or value["$$typeof"] ~= ReactSymbols.REACT_BINDING_TYPE then
				local message = ("Expected arg #1 to contain only bindings, but key %q had a non-binding value"):format(
					tostring(key)
				)
				error(message, 2)
			end
		end
	end

	local impl = {}

	local function getValue()
		local value = {}

		for key, upstream in pairs(upstreamBindings) do
			value[key] = upstream:getValue()
		end

		return value
	end

	function impl.subscribe(callback)
		local disconnects = {}

		for key, upstream in upstreamBindings do
			disconnects[key] = BindingInternalApi.subscribe(upstream, function(_)
				callback(getValue())
			end)
		end

		return function()
			if disconnects == nil then
				return
			end

			for _, disconnect in disconnects do
				disconnect()
			end

			disconnects = nil
		end
	end

	function impl.update(_)
		error("Bindings created by joinBindings(...) cannot be updated directly", 2)
	end

	function impl.getValue()
		return getValue()
	end

	local source
	if ReactGlobals.__DEV__ then
		source = debug.traceback("Joined binding created at:", 2)
	end

	return setmetatable({
		["$$typeof"] = ReactSymbols.REACT_BINDING_TYPE,
		[BindingImpl] = impl,
		_source = source,
	}, BindingPublicMeta)
end

return BindingInternalApi