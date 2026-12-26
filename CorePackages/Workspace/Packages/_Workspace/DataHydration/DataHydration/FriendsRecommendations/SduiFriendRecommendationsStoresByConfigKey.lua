local createSduiFriendRecommendationsStore = require(script.Parent.createSduiFriendRecommendationsStore)

local dict = {}

local function get(value: string?)
	local key = value or "Home"
	local v = dict[key]
	if v == nil then
		v = createSduiFriendRecommendationsStore()
		dict[key] = v
	end
	return v
end

local function dispose(key: string)
	local entry = dict[key]
	if entry then
		entry.dispose()
		dict[key] = nil
	end
end

return {
	get = get,
	dispose = dispose,
}