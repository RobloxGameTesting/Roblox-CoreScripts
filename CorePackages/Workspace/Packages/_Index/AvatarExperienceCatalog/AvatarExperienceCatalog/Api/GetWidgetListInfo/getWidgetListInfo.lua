local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local Http = require(parent.Http)
local Url = Http.Url
local LuauPolyfill = require(parent.LuauPolyfill)

local normalizeWidgetListInfoResponseToWidgetListInfo = require(script.Parent.normalizeWidgetListInfoResponseToWidgetListInfo)
local constants = require(script.Parent.constants)
local WidgetListInfo = require(AvatarExperienceCatalog.Models.WidgetListInfo)
local makeAXResponseHandler = require(AvatarExperienceCatalog.Utils.makeAXResponseHandler)
local WidgetListBreakPointEnum = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListBreakPointEnum)
local WidgetListBreakPointSizeMap = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListBreakPointSizeMap)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local FFlagAXPassScreenSizeToWidgetApi = AvatarExperienceFlags.FFlagAXPassScreenSizeToWidgetApi

local function getWidgetListInfo(callback, requestId: string, context: string?, key)
	local queryString = Url:makeQueryString({
		requestId = requestId,
		context = context,
		screenSize = if FFlagAXPassScreenSizeToWidgetApi and key then WidgetListBreakPointSizeMap[key] else nil,
	})

	local v, v2 = callback(`{Url.APIS_URL}marketplace-widgets/v1/widgets?{queryString}`, "GET")

	local result = makeAXResponseHandler(v, normalizeWidgetListInfoResponseToWidgetListInfo, {
		modelMismatchCounter = constants.FETCH_WIDGET_INFO_MODEL_MISMATCH_COUNTER_NAME,
		latencyCounter = constants.FETCH_WIDGET_INFO_LATENCY_COUNTER_NAME,
	})

	return result, v2
end

return getWidgetListInfo