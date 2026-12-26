local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url
local SduiCapabilities = require(parent.SduiSharedUtilities).SduiCapabilities
local FFlagSduiCapabilityBindings = require(parent.SharedFlags).FFlagSduiCapabilityBindings
local FFlagSduiEdpClientTemplateCache = require(parent.SharedFlags).FFlagSduiEdpClientTemplateCache
local FFlagInfoTableStableItemKeys = require(parent.SharedFlags).FFlagInfoTableStableItemKeys
local FFlagLuaAppEdpMomentVideo = require(parent.SharedFlags).FFlagLuaAppEdpMomentVideo
local FFlagSduiContentRatingLabelIarcSupport = require(parent.SharedFlags).FFlagSduiContentRatingLabelIarcSupport

local function getExperienceDetailsUrl(universeId: string)
	local urlBuilder = UrlBuilder.new({
		base = Url.APIS_URL,
		path = "experience-details-api/v2/universes/{universeId}/experience-details",
	})

	local experienceDetailsUrl = urlBuilder({ universeId = universeId })

	if FFlagSduiCapabilityBindings and not FFlagSduiEdpClientTemplateCache then
		local _ServiceContractsProto = require(parent.ServiceContractsProto)

		local list = {
			"CAPABILITY_SUPPORTS_EDP_PERSISTENT_ACTION_BAR_PLAY_BUTTON",
			"CAPABILITY_SUPPORTS_EDP_BUILD_TAG",
			"CAPABILITY_SUPPORTS_OPEN_EXPERIENCE_STORE_SEE_ALL_WITH_WEBVIEW_FALLBACK_ACTION",
			"CAPABILITY_SUPPORTS_PIN_SHORTCUT_ACTION",
			"CAPABILITY_SUPPORTS_SCALED_PLAY_BUTTON_AND_IMAGE_SIZES",

			"CAPABILITY_SUPPORTS_CONTAINER_QUERIES",
			"CAPABILITY_SUPPORTS_EDP_EARLY_ACCESS_UPSELL",
			FFlagLuaAppEdpMomentVideo and "CAPABILITY_SUPPORTS_EDP_MEDIA_GALLERY_MOMENT_VIDEO" or nil,
		}
		if FFlagInfoTableStableItemKeys then
			table.insert(list, "CAPABILITY_SUPPORTS_EDP_INFO_TABLE_STABLE_ITEM_KEYS")
		end
		if FFlagSduiContentRatingLabelIarcSupport then
			table.insert(list, "CAPABILITY_SUPPORTS_CONTENT_RATING_LABEL_IARC")
		end
		local v = {}

		SduiCapabilities.addToQueryParams(v, list)
		if next(v) ~= nil then
			experienceDetailsUrl = UrlBuilder.addQueryString(experienceDetailsUrl, v)
		end
	end

	return experienceDetailsUrl
end

return getExperienceDetailsUrl