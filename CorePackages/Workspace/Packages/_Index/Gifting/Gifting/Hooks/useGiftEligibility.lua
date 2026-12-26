local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local DataStatus = DataHydration.DataStatus

local CanGiftResponseModel = require(Gifting.Models.CanGiftResponseModel)
local createCanGiftStore = require(Gifting.Stores.createCanGiftStore)
local getCanGiftStore = require(Gifting.Stores.getCanGiftStore)
local GiftEligibility = require(Gifting.Enums.GiftEligibility)
local itemGiftabilityCacheKey = require(Gifting.Stores.itemGiftabilityCacheKey)
local Types = require(Gifting.Types)

local buildItemGiftabilityKey = itemGiftabilityCacheKey.buildItemGiftabilityKey

local v = {}

local function buildItemsSignature(current): string?
	if current == nil or #current == 0 then
		return nil
	end

	local itemGiftabilityKeys = {}
	for _, item in current do
		table.insert(itemGiftabilityKeys, buildItemGiftabilityKey(item))
	end
	return table.concat(itemGiftabilityKeys, ",")
end

local function createEligibilitySignal(p, current)
	local flag = current ~= nil and #current > 0
	local senderEligibility = p.getSenderEligibility()
	local fetchItemGiftabilities =
		if current ~= nil and #current > 0 then p.getAndFetchItemGiftabilities(current) else {}

	return Signals.createComputed(function(p)
		local status = senderEligibility.status(p)
		local data = senderEligibility.data(p)

		local senderEligibility2 = if data ~= nil then data.eligibility else GiftEligibility.Unknown
		local requiredActions = if data ~= nil then data.requiredActions else v

		local flag2 = false
		local flag3 = false
		local flag4 = false

		for _, fetchItemGiftability in fetchItemGiftabilities do
			local status2 = fetchItemGiftability.status(p)
			if status2 == DataStatus.NotReady then
				flag2 = true
			elseif status2 == DataStatus.Failed then
				flag3 = true
			end

			local data2 = fetchItemGiftability.data(p)
			if data2 == nil or not data2.isGiftable then
				flag4 = true
			end
		end

		local isNotReady = status == DataStatus.NotReady or flag2
		local isFailed = status == DataStatus.Failed or flag3
		local areItemsGiftable = flag and not flag2 and not flag3 and not flag4

		return {
			canGift = not isNotReady and not isFailed and senderEligibility2 == GiftEligibility.Eligible and not flag4,
			areItemsGiftable = areItemsGiftable,
			senderEligibility = senderEligibility2,
			requiredActions = requiredActions,
			isLoading = isNotReady,
			hasFailed = isFailed,
		}
	end)
end

local function useGiftEligibility(current, p)
	local store = if p then p.store else nil
	local v = store or getCanGiftStore(false)

	local itemsSignature = buildItemsSignature(current)

	local ref = React.useRef(current)
	ref.current = current

	local eligibilitySignal = React.useMemo(function()
		return createEligibilitySignal(v, ref.current)
	end, { v, itemsSignature })

	return SignalsReact.useSignalState(eligibilitySignal)
end

return useGiftEligibility