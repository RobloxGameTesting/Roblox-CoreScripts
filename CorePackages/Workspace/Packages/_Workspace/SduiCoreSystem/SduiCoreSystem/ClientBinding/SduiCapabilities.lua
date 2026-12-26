local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local SduiCapabilityFlags = require(SduiCoreSystem.ClientBinding.SduiCapabilityFlags)

local resolveRuntimeFlagValues = require(SduiCoreSystem.ClientBinding.resolveRuntimeFlagValues)
local FFlagSduiDefineUnreadRuntimeFlags = require(parent.SharedFlags).FFlagSduiDefineUnreadRuntimeFlags

local SduiCapabilities = {}

function SduiCapabilities.isEnabled(key: string): boolean
	return SduiCapabilityFlags[key] == true
end

function SduiCapabilities.getEnabledCapabilities()
	local enabledCapabilities = {}
	for enabledCapability, sduiCapabilityFlag in SduiCapabilityFlags do
		if sduiCapabilityFlag then
			table.insert(enabledCapabilities, enabledCapability)
		end
	end
	return enabledCapabilities
end

local function resolveNamesToNumbers(list)
	if #list == 0 then
		return {}
	end

	local capability = require(parent.ServiceContractsProto).apppageplatform.shared.capability.Capability

	local result = {}
	for _, item in list do
		local result2 = capability.fromName(item)
		if result2 == nil then
			warn(`SduiCapabilities: unknown capability name {item}`)
		else
			table.insert(result, capability.toNumber(result2))
		end
	end
	return result
end

function SduiCapabilities.createQueryValue(list): string?
	local namesToNumbers = resolveNamesToNumbers(list)
	if #namesToNumbers == 0 then
		return nil
	end

	table.sort(namesToNumbers)
	local texts = table.create(#namesToNumbers)
	for _, namesToNumber in namesToNumbers do
		table.insert(texts, tostring(namesToNumber))
	end
	return table.concat(texts, ",")
end

function SduiCapabilities.addToQueryParams(self, items)
	local list = {}
	for _, item in items do
		if SduiCapabilities.isEnabled(item) then
			table.insert(list, item)
		end
	end
	local queryValue = SduiCapabilities.createQueryValue(list)
	if queryValue ~= nil then
		self.enabledCapabilities = queryValue
	end
end

function SduiCapabilities.getEnabledCapabilityNumbers(enabledCapabilities)
	local enabledCapabilities2 = {}
	for _, enabledCapability in enabledCapabilities do
		if SduiCapabilities.isEnabled(enabledCapability) then
			table.insert(enabledCapabilities2, enabledCapability)
		end
	end
	local namesToNumbers = resolveNamesToNumbers(enabledCapabilities2)
	table.sort(namesToNumbers)
	return namesToNumbers
end

function SduiCapabilities.getEnabledCapabilityNumbersWithoutExtendedMarker()
	local enabledCapabilities = {}
	for _, enabledCapability in SduiCapabilities.getEnabledCapabilities() do
		if enabledCapability ~= "CAPABILITY_SUPPORTS_EXTENDED_CLIENT_CAPABILITIES" then
			table.insert(enabledCapabilities, enabledCapability)
		end
	end
	return SduiCapabilities.getEnabledCapabilityNumbers(enabledCapabilities)
end

function SduiCapabilities.addAllToQueryParams(self)
	local queryValue = SduiCapabilities.createQueryValue(SduiCapabilities.getEnabledCapabilities())
	if queryValue ~= nil then
		self.enabledCapabilities = queryValue
	end
end

local function resolveRuntimeSupportNumbers(types, kind, p: string)
	local ProtoVariableMapper = require(SduiCoreSystem.ClientBinding.ProtoVariableMapper)
	local runtimeSupportNumbers = {}
	for _, kind2 in types do
		local mapped = ProtoVariableMapper.mapLuaEnumFormatToProto(kind2, p, kind)
		if mapped ~= nil then
			local number = kind.toNumber(mapped)
			if number ~= 0 then
				table.insert(runtimeSupportNumbers, number)
			end
		end
	end
	table.sort(runtimeSupportNumbers)
	return runtimeSupportNumbers
end

local flag = false

local function readRuntimeFlag(p: string)
	local success, fastFlag = pcall(game.GetFastFlag, game, p)
	if success and type(fastFlag) == "boolean" then
		return true, fastFlag
	end
	return pcall(game.DefineFastFlag, game, p, false)
end

local function getRuntimeFlagValues()
	local runtimeFlagValues, v, v2 = resolveRuntimeFlagValues(if FFlagSduiDefineUnreadRuntimeFlags then readRuntimeFlag else function(p: string)
		return pcall(game.GetFastFlag, game, p)
	end)

	if not flag and v + v2 > 0 then
		flag = true
		warn(`SduiCapabilities: ignored {v} invalid runtime flag names and {v2} unreadable flags`)
	end
	return runtimeFlagValues
end

local function getRuntimeSupportFields()
	local Shared = require(parent.ServiceContractsProto).apppageplatform.shared
	return {
		registered_ui_component_types = resolveRuntimeSupportNumbers(
			require(SduiCoreSystem.getSduiComponentRegistry)().getRegisteredComponentTypes(),
			Shared.ui_component_type.UiComponentType,
			"UI_COMPONENT_TYPE_"
		),
		registered_action_types = resolveRuntimeSupportNumbers(
			require(SduiCoreSystem.getSduiActionHandlerRegistry)().getRegisteredActionTypes(),
			Shared.actions.ActionType,
			"ACTION_TYPE_"
		),
		runtime_flag_values = getRuntimeFlagValues(),
	}
end

function SduiCapabilities.buildClientCapabilities()
	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local clientCapabilities = ServiceContractsProto.apppageplatform.shared.client_capabilities.ClientCapabilities
	local platform = ServiceContractsProto.apppageplatform.shared.client_capabilities.Platform
	local runtimeSupportFields = {
		enabled_capabilities = SduiCapabilities.getEnabledCapabilityNumbers(SduiCapabilities.getEnabledCapabilities()),
		platform = platform.toNumber("PLATFORM_APP"),
	}
	for k, runtimeSupportField in getRuntimeSupportFields() do
		runtimeSupportFields[k] = runtimeSupportField
	end
	return clientCapabilities.new(runtimeSupportFields)
end

return SduiCapabilities