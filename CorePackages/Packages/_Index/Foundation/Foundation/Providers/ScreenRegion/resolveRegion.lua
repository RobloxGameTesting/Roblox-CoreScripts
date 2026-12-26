local Foundation = script:FindFirstAncestor("Foundation")

local DisplacedBehavior = require(Foundation.Providers.ScreenRegion.DisplacedBehavior)
local RegionOrder = require(Foundation.Providers.ScreenRegion.RegionOrder)
local ScreenRegionKind = require(Foundation.Providers.ScreenRegion.ScreenRegionKind)
local regionPolicies = require(Foundation.Providers.ScreenRegion.regionPolicies)

local function ranksAbove(a, b, data): boolean -- 1 equivalent call inferred from this helper
	if data.order == RegionOrder.Priority then
		local priority, bPriority = a.priority or 0, b.priority or 0
		if priority ~= bPriority then
			return priority > bPriority
		end
	end
	local claimedAt, bClaimedAt = a.claimedAt or 0, b.claimedAt or 0
	if claimedAt ~= bClaimedAt then
		return claimedAt > bClaimedAt
	end
	return a.id > b.id
end

local function resolveRegion(items, data)
	local list = {}
	for _, item in items do
		if item.isOpen and not item.isDismissed then
			table.insert(list, item)
		end
	end
	table.sort(list, function(a, b)
		return ranksAbove(a, b, data) -- inferred equivalent call
	end)

	local valuesByKey = {}
	local dismissed = {}
	local count = 0
	local byKind = {}
	for _, item in list do
		local v = if data.capacityPerKind then data.capacityPerKind[item.kind] else nil
		local v2 = byKind[item.kind] or 0
		if count < data.capacity and (v == nil or v2 < v) then
			valuesByKey[item.id] = item
			count += 1
			byKind[item.kind] = v2 + 1
		elseif data.displaced[item.kind] == DisplacedBehavior.Dismiss then
			dismissed[item.id] = true
		end
	end

	local visible = {}
	for k, value in valuesByKey do
		local found = false

		if data.sequential and not value.isMounted then
			for _, item in items do
				if item.isMounted and valuesByKey[item.id] == nil then
					found = true
					break
				end
			end
		end
		visible[k] = not found
	end

	return {
		visible = visible,
		dismissed = dismissed,
	}
end

return resolveRegion