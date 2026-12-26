local catalogNetworking = script:FindFirstAncestor("CatalogNetworking")
local parent = catalogNetworking.Parent.Parent

local networkRequests = script.networkRequests
local createGetItemAndBundleDetails = require(networkRequests.createGetItemAndBundleDetails)

local Types = require(script.Types)
local SharedFlags = require(parent.SharedFlags)
local FFlagSocialEnableProfileInspectAndBuy = SharedFlags.FFlagSocialEnableProfileInspectAndBuy

local function createRequestThunks(p)
	return {
		GetItemAndBundleDetails = createGetItemAndBundleDetails(p),
	}
end

return {
	config = createRequestThunks,
	PurchaseDetailsStore =
		if FFlagSocialEnableProfileInspectAndBuy then require(script.stores.PurchaseDetailsStore) else nil,

	CollectibleProductIdStore =
		if FFlagSocialEnableProfileInspectAndBuy then require(script.stores.CollectibleProductIdStore) else nil,

	BundleOwnershipStore =
		if FFlagSocialEnableProfileInspectAndBuy then require(script.stores.BundleOwnershipStore) else nil,

	ItemDetailsStore = if FFlagSocialEnableProfileInspectAndBuy then require(script.stores.ItemDetailsStore) else nil,

	["jest.config"] = script["jest.config"],
}