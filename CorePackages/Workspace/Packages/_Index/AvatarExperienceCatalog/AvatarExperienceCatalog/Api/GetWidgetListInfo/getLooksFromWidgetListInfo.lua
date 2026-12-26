local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local Http = require(parent.Http)
local Url = Http.Url
local LuauPolyfill = require(parent.LuauPolyfill)

local normalizeWidgetListInfoResponseToWidgetListInfo = require(script.Parent.normalizeWidgetListInfoResponseToWidgetListInfo)
local constants = require(script.Parent.constants)
local WidgetListInfo = require(AvatarExperienceCatalog.Models.WidgetListInfo)
local makeAXResponseHandler = require(AvatarExperienceCatalog.Utils.makeAXResponseHandler)

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXAvatarTabLooksYouMayAlsoLike = AvatarExperienceFlags.FFlagAXAvatarTabLooksYouMayAlsoLike

local function getLooksFromWidgetListInfo(callback, requestId: string, query: string?, p, p2: string?)
	local context = "avatarTab"
	if p and p.LooksWidgetContextForOrganicContent then
		context = p.LooksWidgetContextForOrganicContent
	end

	if FFlagAXAvatarTabLooksYouMayAlsoLike and p2 then
		context = p2
	end

	local queryString = Url:makeQueryString({
		query = query,
		context = context,
		requestId = requestId,
	})

	local v, v2 = callback(`{Url.APIS_URL}marketplace-widgets/v1/widgets?{queryString}`, "GET")

	local result = makeAXResponseHandler(v, normalizeWidgetListInfoResponseToWidgetListInfo, {
		modelMismatchCounter = constants.FETCH_WIDGET_INFO_MODEL_MISMATCH_COUNTER_NAME,
		latencyCounter = constants.FETCH_WIDGET_INFO_LATENCY_COUNTER_NAME,
	})

	return result, v2
end

return getLooksFromWidgetListInfo