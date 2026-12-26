local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiTemplateStore = SduiSharedUtilities.getSduiTemplateStore
local SduiApiStorePostConfigContentType = SduiSharedUtilities.SduiApiStorePostConfigContentType
local SduiCapabilities = SduiSharedUtilities.SduiCapabilities
local getExperienceDetailsUrl = require(script.Parent.getExperienceDetailsUrl)
local getExperienceDetailsPageKey = require(script.Parent.getExperienceDetailsPageKey)
local FFlagSduiEdpClientTemplateCache = require(parent.SharedFlags).FFlagSduiEdpClientTemplateCache

local function buildExperienceDetailsPageRequest(p: string, loadTimer)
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

	return {
		responseType = SduiResponseType.Protobuf,
		url = getExperienceDetailsUrl(p),
		surfaceKey = AppPage.ExperienceDetail,
		configKey = getExperienceDetailsPageKey(p),
		loadTimer = loadTimer,
		apiProto = experience_details_page.ExperienceDetailsPageResponse,
		postConfig = if FFlagSduiEdpClientTemplateCache then v else nil,
		enableTemplateCache = if FFlagSduiEdpClientTemplateCache then true else nil,
	}
end

return buildExperienceDetailsPageRequest