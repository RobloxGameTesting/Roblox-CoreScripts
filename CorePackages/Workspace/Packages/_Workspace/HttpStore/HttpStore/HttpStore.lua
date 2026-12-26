local parent = script.Parent

local parent2 = parent.Parent
local Signals = require(parent2.Signals)
local InternalHttpStore = require(parent2.InternalHttpStore)
local createHttpStore = require(script.Parent.createHttpStore)

local httpStore

local signal, fn = Signals.createSignal(nil)

local HttpStore = {}

function HttpStore._create(p)
	httpStore = createHttpStore(p)
	fn(httpStore)
	return httpStore
end

function HttpStore._dispose()
	local result = signal()
	if result ~= nil then
		result.cancelAll()
	end
	fn(nil)
end

function HttpStore.get(p)
	return signal(p)
end

return HttpStore