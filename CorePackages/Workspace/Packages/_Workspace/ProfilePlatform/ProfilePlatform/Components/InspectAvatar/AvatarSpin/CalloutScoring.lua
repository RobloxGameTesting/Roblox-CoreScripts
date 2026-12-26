local ItemAnchors = require(script.Parent.ItemAnchors)
local ItemVisibility = require(script.Parent.ItemVisibility)

local dict = {
	purchasable = 3,
	resale = 3,
	owned = 2,
	unavailable = 1,
}

local CalloutScoring = {
	APPEAR_WEIGHT = 0.45,
	KEEP_WEIGHT = 0.3,
	PIN_WEIGHT = 0.15,
}

function CalloutScoring.viewCoverage(items)
	local count = 0
	for i = 0, 71 do
		local angle = i / 72 * 2 * math.pi
		local vector3 = Vector3.new(math.sin(angle), 0, -math.cos(angle))
		local maxFacingWeight = 0
		for _, item in items do
			maxFacingWeight = math.max(
				maxFacingWeight,
				ItemVisibility.facingWeight(item, CFrame.identity, vector3, Vector3.zero)
			)
		end
		if maxFacingWeight >= 0.6 then
			count += 1
		end
	end
	return count / 72
end

function CalloutScoring.priceRanks(items)
	local list = {}
	local set = {}
	for _, item in items do
		if not set[item] then
			set[item] = true
			table.insert(list, item)
		end
	end
	table.sort(list)
	local dict = {}
	for i, item in list do
		dict[item] = i - 1
	end
	local result = {}
	for k, item in items do
		result[k] = dict[item]
	end
	return result
end

function CalloutScoring.score(p: number, key: string, p2: number, p3: number)
	local product = p * ((1 - p2) * 0.8 + 1)
	return dict[key] * 10000 + p3 * 2 + product
end

function CalloutScoring.isLastResort(kind: string): boolean
	return kind == "unavailable"
end

function CalloutScoring.isEligible(p: number, flag: boolean, flag2: boolean): boolean
	if flag2 then
		return p > 0.15
	end
	return (if flag then 0.3 else 0.45) <= p
end

return CalloutScoring