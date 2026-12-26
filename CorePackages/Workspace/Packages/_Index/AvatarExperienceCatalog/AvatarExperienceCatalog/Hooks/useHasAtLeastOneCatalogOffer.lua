local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local useAXCatalogStoreContext = require(AvatarExperienceCatalog.Context.useAXCatalogStoreContext)
local createCatalogOffersBannerStore = require(AvatarExperienceCatalog.Stores.createCatalogOffersBannerStore)

local signal = Signals.createSignal(nil)

local function useHasAtLeastOneCatalogOffer(): boolean
	local axCatalogStoreContext = useAXCatalogStoreContext()
	local catalogOffersBannerStore = axCatalogStoreContext.catalogOffersBannerStore

	local v
	if catalogOffersBannerStore ~= nil then
		v = catalogOffersBannerStore.getPayload
	else
		v = signal
	end

	local signalState = useSignalState(v)

	if signalState == nil then
		return false
	end
	local offers = signalState.offers
	return offers ~= nil and #offers > 0
end

return useHasAtLeastOneCatalogOffer