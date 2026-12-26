local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local Cryo = require(parent.Cryo)
local tutils = require(parent.tutils)

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local validateInterface = require(SduiCoreSystem.validateInterface)
local SduiTemplateInterface = SduiConfigTypes.SduiTemplateInterface

local v = {}

local function deepJoinArrays(p, list) -- 2 equivalent calls inferred from this helper
	list = list or {}

	local copy = tutils.deepCopy(p)
	for _, v in copy do
		table.insert(list, v)
	end
	return list
end

local function deepJoin(props, props2)
	if not props then
		return props2
	end

	props2 = props2 or v

	local copy = tutils.deepCopy(props)
	for k, item in props2 do
		if typeof(item) == "table" then
			copy[k] = deepJoin(copy[k], item)
		else
			copy[k] = item
		end
	end

	return copy
end

local SduiTemplateRegistry = {}
SduiTemplateRegistry.__index = SduiTemplateRegistry

function SduiTemplateRegistry.new(registeredTemplates)
	local self = {
		_registeredTemplates = registeredTemplates or {},
	}
	setmetatable(self, SduiTemplateRegistry)

	return self
end

function SduiTemplateRegistry:getTemplate(key: string)
	return self._registeredTemplates[key]
end

function SduiTemplateRegistry:shouldResolveTemplate(p): boolean
	return p.templateKey ~= nil and p.templateKey ~= "NONE"
end

function SduiTemplateRegistry:resolveTemplateForConfig(registeredTemplate, p, options): boolean
	local templateKey = registeredTemplate.templateKey
	if not templateKey or templateKey == "NONE" then
		return true
	end
	assert(templateKey, "templateKey must exist")

	options = options or {}
	assert(options, "seen exists")
	if options[registeredTemplate] then
		p.dependencies.logger.reportError(SduiErrors.SduiErrorType.DetectedCycleInTemplates, {
			componentType = registeredTemplate.componentType,
			value = templateKey,
			message = `Found cycle in template with key {templateKey}`,
		}, p.appPage)
		registeredTemplate.templateKey = "NONE"
		return false
	end
	options[registeredTemplate] = true

	local registeredTemplate2 = self._registeredTemplates[templateKey]
	if registeredTemplate2 == nil then
		p.dependencies.logger.reportError(SduiErrors.SduiErrorType.FailedToFindTemplate, {
			componentType = registeredTemplate.componentType,
			value = templateKey,
			message = `Failed to find template for key {templateKey}`,
		}, p.appPage)
		registeredTemplate.templateKey = "NONE"
		return false
	end
	assert(registeredTemplate2, "template exists")

	local success, result = validateInterface(registeredTemplate2, SduiTemplateInterface, false)
	if not success then
		p.dependencies.logger.reportError(SduiErrors.SduiErrorType.InvalidComponentConfig, {
			message = `Invalid Template for templateKey {templateKey}. err: {result}`,
			componentType = registeredTemplate.componentType or registeredTemplate2.componentType,
			name = templateKey,
		}, p.appPage)
	end

	SduiTemplateRegistry.resolveTemplateForConfig(self, registeredTemplate2, p, options)

	registeredTemplate.templateKey = "NONE"

	if not registeredTemplate.componentType then
		registeredTemplate.componentType = registeredTemplate2.componentType
	elseif
		registeredTemplate.componentType
		and registeredTemplate2.componentType
		and registeredTemplate.componentType ~= registeredTemplate2.componentType
	then
		p.dependencies.logger.reportError(SduiErrors.SduiErrorType.ComponentTypeMismatchWithTemplate, {
			componentType = registeredTemplate.componentType,
			value = templateKey,
			message = `Mismatch in componentType for template {templateKey}. Component {registeredTemplate.componentType} and template {registeredTemplate2.componentType}`,
		}, p.appPage)
		return false
	end

	if registeredTemplate2.analyticsData then
		registeredTemplate.analyticsData = Cryo.Dictionary.join(
			registeredTemplate2.analyticsData,
			registeredTemplate.analyticsData or v
		)
	end

	if registeredTemplate2.props then
		local success2, result2 = pcall(function()
			return deepJoin(registeredTemplate2.props, registeredTemplate.props)
		end)
		if success2 then
			registeredTemplate.props = result2
		else
			p.dependencies.logger.reportError(SduiErrors.SduiErrorType.FailedToJoinTemplateProps, {
				componentType = registeredTemplate.componentType,
				value = templateKey,
				message = result2,
			}, p.appPage)
		end
	end

	if registeredTemplate2.children then
		registeredTemplate.children = deepJoinArrays(registeredTemplate2.children, registeredTemplate.children) -- inferred equivalent call
	end

	if registeredTemplate2.conditionalProps then
		registeredTemplate.conditionalProps = deepJoinArrays( -- inferred equivalent call
			registeredTemplate2.conditionalProps,
			registeredTemplate.conditionalProps
		)
	end

	return true
end

return SduiTemplateRegistry