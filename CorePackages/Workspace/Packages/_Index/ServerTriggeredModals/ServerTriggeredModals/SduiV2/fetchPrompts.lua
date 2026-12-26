local HttpService = game:GetService("HttpService")

local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local PromptsEntryPoint = require(script.Parent.PromptsEntryPoint)
local PromptsTypes = require(script.Parent.Types.PromptsTypes)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase

local NativePushNotificationPermissionPrompt = require(parent.NotificationsUpsell).NativePushNotificationPermissionPrompt
local ChatPushUpsellLegacyPrompt = require(parent.NotificationsUpsell).ChatPushUpsellLegacyPrompt

local SduiResponseType = SduiSharedUtilities.SduiResponseType
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local parsePageEntriesFromResponse = SduiSharedUtilities.SduiProtobufResponseHelpers.parsePageEntriesFromResponse

local FFlagSduiAllowNoConfigsBuilt = require(parent.SharedFlags).FFlagSduiAllowNoConfigsBuilt
local FFlagSduiExtendedCapabilitiesPrompts = require(parent.SharedFlags).FFlagSduiExtendedCapabilitiesPrompts

local FFlagPushNotificationsUpsellHomePromptsExperiment = require(parent.SharedFlags).FFlagPushNotificationsUpsellHomePromptsExperiment
local FFlagSplitPaneEducationalTour = require(parent.SharedFlags).FFlagSplitPaneEducationalTour

local SplitPaneTourPrompt = if FFlagSplitPaneEducationalTour then require(script.Parent.SplitPaneTourPrompt) else nil

local FFlagPlusUpsellSheetHomePrompt = require(ServerTriggeredModals.Flags.FFlagPlusUpsellSheetHomePrompt)

local PlusUpsellSheetPrompt =
	if FFlagPlusUpsellSheetHomePrompt then require(script.Parent.PlusUpsellSheetPrompt) else nil

local FFlagPromptsEdpOpenReplaceOnFetch = require(parent.SharedFlags).FFlagPromptsEdpOpenReplaceOnFetch
local FFlagChatPushUpsellPromptsEnabled = require(parent.SharedFlags).FFlagChatPushUpsellPromptsEnabled
local FFlagEventRsvpPushUpsellEnabled = require(parent.SharedFlags).FFlagEventRsvpPushUpsellEnabled

local function getPromptsUrl(entryPoint, clientAttributes, promptStyles)
	local query = { entryPoint = entryPoint }

	if promptStyles ~= nil then
		query.promptStyle = table.concat(promptStyles, ",")
	end
	local urlBuilder = UrlBuilder.new({
		base = UrlBase.APIS,
		path = "modals-api/v1/prompts",
		query = query,
	})
	local result = urlBuilder()
	if clientAttributes == nil then
		return result
	end

	local urlEncode = HttpService:UrlEncode(HttpService:JSONEncode(clientAttributes))
	return `{result}&clientAttributes={urlEncode}`
end

local function isChatLandingRequest(data) -- 1 equivalent call inferred from this helper
	return FFlagChatPushUpsellPromptsEnabled and data.entryPoint == PromptsEntryPoint.ChatLandingOpen
end

local function getParsePageEntriesFromResponse(data, callback)
	if
		FFlagEventRsvpPushUpsellEnabled
		and data.entryPoint == PromptsEntryPoint.AppEventRsvpGoing
		and callback ~= nil
	then
		return function(p)
			local pageEntriesFromResponse = parsePageEntriesFromResponse(p)
			callback(pageEntriesFromResponse)
			return pageEntriesFromResponse
		end
	elseif isChatLandingRequest(data) then -- inferred equivalent call
		return function(p)
			ChatPushUpsellLegacyPrompt.handlePromptsResponse(p)
			return parsePageEntriesFromResponse(p)
		end
	end

	if
		data.entryPoint == PromptsEntryPoint.HomepageLaunch
		and (
			FFlagPushNotificationsUpsellHomePromptsExperiment and NativePushNotificationPermissionPrompt.isEnabled()
			or FFlagSplitPaneEducationalTour
			or FFlagPlusUpsellSheetHomePrompt
		)
	then
		return function(p)
			if
				FFlagPushNotificationsUpsellHomePromptsExperiment
				and NativePushNotificationPermissionPrompt.isEnabled()
			then
				NativePushNotificationPermissionPrompt.handlePromptsResponse(p)
			end
			if FFlagSplitPaneEducationalTour then
				SplitPaneTourPrompt.handlePromptsResponse(p)
			end
			if FFlagPlusUpsellSheetHomePrompt then
				PlusUpsellSheetPrompt.handlePromptsResponse(p)
			end
			return parsePageEntriesFromResponse(p)
		end
	end

	return nil
end

local function fetchPrompts(data, flag: boolean?, callback)
	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local getEligiblePromptsResponse = ServiceContractsProto.apppageplatform.prompts.prompts.GetEligiblePromptsResponse
	local getEligiblePromptsRequest = ServiceContractsProto.apppageplatform.prompts.prompts.GetEligiblePromptsRequest

	local clientCapabilities
	if FFlagSduiExtendedCapabilitiesPrompts then
		clientCapabilities = SduiSharedUtilities.SduiCapabilities.buildClientCapabilities()
	end

	local v = {
		entry_points = { data.entryPoint },
		client_attributes = data.clientAttributes,
		client_capabilities = clientCapabilities,
		prompt_styles = data.promptStyles,
	}

	local ifNeeded = getSduiApiStore().fetchIfNeeded({
		responseType = SduiResponseType.ProtobufJson,
		url = if FFlagSduiExtendedCapabilitiesPrompts
			then UrlBuilder.new({
				base = UrlBase.APIS,
				path = "modals-api/v1/prompts",
			})()
			else getPromptsUrl(data.entryPoint, data.clientAttributes, data.promptStyles),
		surfaceKey = data.surfaceKey,
		configKey = data.configKey,
		clearOnEmptyResponse = data.clearOnEmptyResponse,
		replaceOnFetch = if FFlagPromptsEdpOpenReplaceOnFetch then data.replaceOnFetch else nil,
		allowNoConfigsBuilt = if FFlagSduiAllowNoConfigsBuilt then data.allowNoConfigsBuilt else nil,
		loadTimer = data.loadTimer,
		apiProto = getEligiblePromptsResponse,
		parsePageEntriesFromResponse = getParsePageEntriesFromResponse(data, callback),
		postConfig = if FFlagSduiExtendedCapabilitiesPrompts
			then {
				contentType = SduiSharedUtilities.SduiApiStorePostConfigContentType.Proto,
				protoMessage = getEligiblePromptsRequest,
				body = getEligiblePromptsRequest.new(v),
			}
			else nil,
	}, flag)
	return if FFlagEventRsvpPushUpsellEnabled then ifNeeded else nil
end

return fetchPrompts