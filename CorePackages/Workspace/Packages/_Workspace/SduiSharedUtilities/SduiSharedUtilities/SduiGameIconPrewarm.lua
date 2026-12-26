local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local DataHydration = require(parent.DataHydration)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)

local function collectUniverseIds(items, dict)
	if type(items) ~= "table" then
		return
	end
	for k, item in items do
		if k == "universe_id" and (type(item) == "string" or type(item) == "number") then
			dict[tostring(item)] = true
		elseif type(item) == "table" then
			collectUniverseIds(item, dict)
		end
	end
end

local function prewarmIcons(items, p)
	local v = {}
	for _, item in items do
		collectUniverseIds(item, v)
	end

	local keys = {}
	for key in v do
		table.insert(keys, key)
	end
	if #keys > 0 then
		DataHydration.Game.getGameIconStore(false).getAndFetchGameIcons(keys, p)
	end
end

local function prewarmSmallIcons(items)
	prewarmIcons(items, DataHydration.Game.GameIconSize.Small)
end

local function prewarmLargeIcons(items)
	prewarmIcons(items, DataHydration.Game.GameIconSize.Large)
end

return {
	collectUniverseIds = collectUniverseIds,
	prewarmSmallIcons = prewarmSmallIcons,
	prewarmLargeIcons = prewarmLargeIcons,
}