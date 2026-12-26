local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local getSduiTemplateStore = SduiSharedUtilities.getSduiTemplateStore
local SduiApiStorePostConfigContentType = SduiSharedUtilities.SduiApiStorePostConfigContentType
local SduiCapabilities = SduiSharedUtilities.SduiCapabilities
local getExperienceDetailsUrl = require(script.Parent.getExperienceDetailsUrl)
local getExperienceDetailsPageKey = require(script.Parent.getExperienceDetailsPageKey)
local SharedFlags = require(parent.SharedFlags)
local FFlagSduiEdpClientTemplateCache = SharedFlags.FFlagSduiEdpClientTemplateCache
local FFlagLuaAppEdpPrefetch = SharedFlags.FFlagLuaAppEdpPrefetch
local TimeToInteractiveTracker = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker
local EDPTTIConstants = require(parent.GameDetailTelemetry).EDPTTIConstants
local buildExperienceDetailsPageRequest = require(script.Parent.buildExperienceDetailsPageRequest)
local ExperienceDetailsPrefetch = require(script.Parent.ExperienceDetailsPrefetch)

local object = if FFlagLuaAppEdpPrefetch then setmetatable({}, { __mode = "k" }) else nil

local function fetchWithPrefetchStatus(p: string, loadTimer, flag: boolean?)
	local experienceDetailsPageRequest = buildExperienceDetailsPageRequest(p, loadTimer)

	local prefetch = ExperienceDetailsPrefetch.takePrefetchStatus(experienceDetailsPageRequest.configKey)
	local ifNeeded = getSduiApiStore().fetchIfNeeded(experienceDetailsPageRequest, prefetch == "failed" or flag)

	if not object[loadTimer] then
		object[loadTimer] = true

		TimeToInteractiveTracker.updateMetadata(EDPTTIConstants.EDP_TTI_EVENT_NAME, {
			prefetch = prefetch,
		})
	end
	return ifNeeded
end

local function fetchExperienceDetailsPage(p: string, loadTimer, flag: boolean?)
	if FFlagLuaAppEdpPrefetch then
		return fetchWithPrefetchStatus(p, loadTimer, flag)
	end

	local experienceDetailsUrl = getExperienceDetailsUrl(p)

	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local experience_details_page = ServiceContractsProto.apppageplatform.experiencedetails.experience_details_page

	local v
	if FFlagSduiEdpClientTemplateCache then
		local clientCapabilities = SduiCapabilities.buildClientCapabilities()

		local cachedRobloxComponentToTemplateId = getSduiTemplateStore().getCachedRobloxComponentToTemplateId(AppPage.ExperienceDetail)

		v = {
			contentType = SduiApiStorePostConfigContentType.Proto,
			protoMessage = experience_details_page.ExperienceDetailsPageRequest,
			body = {
				cached_roblox_component_to_template_id = cachedRobloxComponentToTemplateId,
				client_capabilities = clientCapabilities,
			},
		}
	end

	getSduiApiStore().fetchIfNeeded({
		responseType = SduiResponseType.Protobuf,
		url = experienceDetailsUrl,
		surfaceKey = AppPage.ExperienceDetail,
		configKey = getExperienceDetailsPageKey(p),
		loadTimer = loadTimer,
		apiProto = experience_details_page.ExperienceDetailsPageResponse,
		postConfig = if FFlagSduiEdpClientTemplateCache then v else nil,
		enableTemplateCache = if FFlagSduiEdpClientTemplateCache then true else nil,
	}, flag)
	return nil
end

return fetchExperienceDetailsPage