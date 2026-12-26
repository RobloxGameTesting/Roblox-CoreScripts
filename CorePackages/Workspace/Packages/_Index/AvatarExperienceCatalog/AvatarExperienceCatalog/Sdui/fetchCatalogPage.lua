local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local Promise = require(parent.Promise)
local LuauPolyfill = require(parent.LuauPolyfill)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local SduiApiStorePostConfigContentType = SduiSharedUtilities.SduiApiStorePostConfigContentType
local avatarScreen = require(parent.AvatarExperienceNavigation).Enums.AvatarScreen

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXFetchCatalogPageReturnsPromise = AvatarExperienceFlags.FFlagAXFetchCatalogPageReturnsPromise

local getCatalogPageUrl = require(script.Parent.Utils.getCatalogPageUrl)
local getCatalogConfigKey = require(script.Parent.Utils.getCatalogConfigKey)
local normalizeScreenSizeForWire = require(parent.AvatarExperienceCommon).Utils.normalizeScreenSizeForWire

local function fetchCatalogPage(p, loadTimer, p2)
	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local marketplace_catalog_page = ServiceContractsProto.apppageplatform.marketplacecatalog.marketplace_catalog_page

	local clone = table.clone(p)
	clone.screenSize = normalizeScreenSizeForWire(p.screenSize)

	local forceRefresh = p2 ~= nil and p2.forceRefresh == true
	local ifNeeded = getSduiApiStore().fetchIfNeeded({
		responseType = SduiResponseType.Protobuf,
		url = getCatalogPageUrl(),
		surfaceKey = avatarScreen.Catalog,
		configKey = getCatalogConfigKey(clone.context, clone.screenSize),
		loadTimer = loadTimer,
		apiProto = marketplace_catalog_page.MarketplaceCatalogPageResponse,
		postConfig = { body = clone, contentType = SduiApiStorePostConfigContentType.Json },
	}, forceRefresh)

	if FFlagAXFetchCatalogPageReturnsPromise then
		return ifNeeded or Promise.resolve()
	end

	return nil
end

return fetchCatalogPage