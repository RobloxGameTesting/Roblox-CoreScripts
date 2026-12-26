local set = {}

local function hasSeenOfferId(key: string): boolean
	return set[key] == true
end

local function addOfferId(key: string)
	set[key] = true
end

local function clearOfferIds()
	set = {}
end

return {
	hasSeenOfferId = hasSeenOfferId,
	addOfferId = addOfferId,
	clearOfferIds = clearOfferIds,
}