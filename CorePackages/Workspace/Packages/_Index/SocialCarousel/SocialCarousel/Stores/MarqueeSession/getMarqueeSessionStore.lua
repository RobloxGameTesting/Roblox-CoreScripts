local createMarqueeSessionStore = require(script.Parent.createMarqueeSessionStore)

local marqueeSessionStores = {}

local function getMarqueeSessionStore(key: string)
	local marqueeSessionStore = marqueeSessionStores[key]
	if marqueeSessionStore ~= nil then
		return marqueeSessionStore
	end
	local marqueeSessionStore2 = createMarqueeSessionStore()
	marqueeSessionStores[key] = marqueeSessionStore2
	return marqueeSessionStore2
end

local function resetMarqueeSessionStores()
	table.clear(marqueeSessionStores)
end

return {
	getMarqueeSessionStore = getMarqueeSessionStore,
	resetMarqueeSessionStores = resetMarqueeSessionStores,
}