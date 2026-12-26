local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local Signals = require(parent.Signals)

local entries = {}

local function getOrCreateEntry(key: string) -- 2 equivalent calls inferred from this helper
	local entry = entries[key]
	if entry == nil then
		local signal, set = Signals.createSignal(nil)
		entry = { get = signal, set = set }
		entries[key] = entry
	end
	return entry
end

local function setRouteOnScreen(p: string, routeOnScreen)
	getOrCreateEntry(p).set(routeOnScreen) -- inferred equivalent call
end

local function getRouteOnScreen(p, p2: string)
	return getOrCreateEntry(p2).get(p) -- inferred equivalent call
end

local function _resetForTest()
	table.clear(entries)
end

return {
	setRouteOnScreen = setRouteOnScreen,
	getRouteOnScreen = getRouteOnScreen,
	_resetForTest = _resetForTest,
}