local LocalizationService = game:GetService("LocalizationService")

local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local SduiApiStorePostConfig = require(SduiSharedUtilities.SduiApiStorePostConfig)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)
local SduiSurfaceToDisplayLocation = require(SduiSharedUtilities.SduiSurfaceToDisplayLocation)
local getSduiTemplateStore = require(SduiSharedUtilities.getSduiTemplateStore)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local ServiceContractsProto = require(parent.ServiceContractsProto)
local UrlBuilder = require(parent.UrlBuilder)

local SduiCapabilities = SduiCoreSystem.SduiCapabilities
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiLogger = SduiCoreSystem.SduiLogger
local displayLocation = ServiceContractsProto.apppageplatform.shared.display_location.DisplayLocation
local template_api_messages = ServiceContractsProto.apppageplatform.templates.template_api_messages

local function getTemplatesUrl(): string -- 1 equivalent call inferred from this helper
	return `{UrlBuilder.UrlBase.APIS}/landing-page-api/v1/templates`
end

local function resolveSurfaceKey(name: string, data)
	local entry = SduiSurfaceToDisplayLocation[name]
	if entry == nil then
		SduiLogger.reportError(SduiErrors.SduiErrorType.CodeError, {
			name = name,
			message = `Unmapped SDUI surfaceKey {name}`,
		}, name)
		return
	end

	local success, result = pcall(displayLocation.toNumber, entry)
	if not success or type(result) ~= "number" then
		SduiLogger.reportError(SduiErrors.SduiErrorType.CodeError, {
			name = name,
			message = `Invalid DisplayLocation {entry} for surfaceKey {name}`,
		}, name)
		return
	end

	if not data.uniqueDisplayLocationNumbers[result] then
		data.uniqueDisplayLocationNumbers[result] = true
		table.insert(data.displayLocationNumbers, result)
	end

	local surfaceKey = data.surfaceKeysByDisplayLocation[entry]
	if surfaceKey == nil then
		surfaceKey = {}
		data.surfaceKeysByDisplayLocation[entry] = surfaceKey
	end
	if not table.find(surfaceKey, name) then
		table.insert(surfaceKey, name)
	end
end

local function resolveSurfaceKeys(surfaceKeys)
	local data = {
		displayLocationNumbers = {},
		uniqueDisplayLocationNumbers = {},
		surfaceKeysByDisplayLocation = {},
	}
	for _, surfaceKey in surfaceKeys do
		resolveSurfaceKey(surfaceKey, data)
	end

	if #data.displayLocationNumbers == 0 then
		if #surfaceKeys == 0 then
			SduiLogger.reportError(
				SduiErrors.SduiErrorType.CodeError,
				{ name = "SduiTemplateApi", message = "At least one surfaceKey is required" },
				"Unknown"
			)
		end
		return nil
	end

	table.sort(data.displayLocationNumbers)
	return data
end

local function getDisplayLocationValues(displayLocationNumbers) -- 1 equivalent call inferred from this helper
	local texts = table.create(#displayLocationNumbers)
	for _, displayLocationNumber in displayLocationNumbers do
		table.insert(texts, tostring(displayLocationNumber))
	end
	return texts
end

local function buildCachedComponentMappings(displayLocationNumbers, surfaceKeysByDisplayLocation)
	local displayLocationTemplateMappings = {}
	local sduiTemplateStore = getSduiTemplateStore()
	for _, display_location in displayLocationNumbers do
		local key = displayLocation.fromNumber(display_location)
		local roblox_component_to_template_id = {}
		local surfaceKey = surfaceKeysByDisplayLocation[key] or {}
		for _, v in surfaceKey do
			for k, v2 in sduiTemplateStore.getCachedRobloxComponentToTemplateId(v) do
				roblox_component_to_template_id[k] = v2
			end
		end
		if next(roblox_component_to_template_id) then
			table.insert(
				displayLocationTemplateMappings,
				template_api_messages.DisplayLocationTemplateMapping.new({
					display_location = display_location,
					roblox_component_to_template_id = roblox_component_to_template_id,
				})
			)
		end
	end

	return displayLocationTemplateMappings
end

local function buildPostConfigWithRuntimeSupport(surfaceKeys, locale: string, client_capabilities)
	local getTemplatesRequest = template_api_messages.GetTemplatesRequest.new({
		display_locations = surfaceKeys.displayLocationNumbers,
		client_capabilities = client_capabilities,
		cached_component_mappings = buildCachedComponentMappings(
			surfaceKeys.displayLocationNumbers,
			surfaceKeys.surfaceKeysByDisplayLocation
		),
		locale = locale,
	})

	return {
		contentType = SduiApiStorePostConfig.SduiApiStorePostConfigContentType.Proto,
		protoMessage = template_api_messages.GetTemplatesRequest,
		body = getTemplatesRequest,
	}
end

local function createRequest(p)
	local surfaceKeys = resolveSurfaceKeys(p.surfaceKeys)
	if surfaceKeys == nil then
		return nil
	end
	local locale = p.locale or LocalizationService.RobloxLocaleId
	local clone = table.clone(SduiCapabilities.getEnabledCapabilities())
	table.sort(clone)
	local clientCapabilities = SduiCapabilities.buildClientCapabilities()
	return {
		url = getTemplatesUrl(), -- inferred equivalent call
		cacheKey = `sdui-template-api:{table.concat(
			getDisplayLocationValues(surfaceKeys.displayLocationNumbers),
			","
		)}:{locale}:{table.concat(clone, ",")}`, -- inferred equivalent call
		postConfig = buildPostConfigWithRuntimeSupport(surfaceKeys, locale, clientCapabilities),
		responseProto = template_api_messages.GetTemplatesResponse,
		surfaceKeysByDisplayLocation = surfaceKeys.surfaceKeysByDisplayLocation,
	}
end

local function getDisplayLocationName(display_location) -- 2 equivalent calls inferred from this helper
	if type(display_location) == "number" then
		local success, result = pcall(displayLocation.fromNumber, display_location)

		return if success then result else nil
	end
	return display_location
end

local function extractTemplates(p)
	local templates = {}
	if p.templates then
		for k, template in p.templates do
			if template.template then
				templates[k] = template.template
			end
		end
	end
	return templates
end

local function parseResponseForSurface(p, key: string)
	local entry = SduiSurfaceToDisplayLocation[key]
	local templates = extractTemplates(p)
	local roblox_component_to_template_id = {}
	if p.component_mappings then
		for _, component_mapping in p.component_mappings do
			if getDisplayLocationName(component_mapping.display_location) == entry then -- inferred equivalent call
				roblox_component_to_template_id = component_mapping.roblox_component_to_template_id
				break
			end
		end
	end

	local templates2 = {}
	local sduiTemplateStore = getSduiTemplateStore()
	for k, v in roblox_component_to_template_id do
		local template = templates[v] or sduiTemplateStore.getTemplate(v)
		if template then
			templates2[k] = template
		end
	end
	return templates, templates2, roblox_component_to_template_id
end

local function storeResponse(p, p2)
	local sduiTemplateStore = getSduiTemplateStore()
	sduiTemplateStore.addTemplates(extractTemplates(p))
	if p.component_mappings then
		for _, component_mapping in p.component_mappings do
			local displayLocationName = getDisplayLocationName(component_mapping.display_location) -- inferred equivalent call
			if displayLocationName == nil then
				local _, value = next(p2.surfaceKeysByDisplayLocation)
				local v = if value then value[1] else "Unknown"
				SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToMapRobloxComponentToTemplate, {
					name = tostring(component_mapping.display_location),
					message = `Unknown DisplayLocation {component_mapping.display_location}`,
				}, v)
			else
				local surfaceKey = p2.surfaceKeysByDisplayLocation[displayLocationName]
				if surfaceKey then
					for _, v in surfaceKey do
						sduiTemplateStore.recordSurfaceTemplates(v, component_mapping.roblox_component_to_template_id)
					end
				end
			end
		end
	end
	sduiTemplateStore.addLocalizedLiterals(p.localized_literals or {})
	return p
end

return {
	createRequest = createRequest,
	parseResponseForSurface = parseResponseForSurface,
	storeResponse = storeResponse,
}