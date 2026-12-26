local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local React = require(parent.React)

local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)

local function createSduiComponentRegistry()
	local valuesByKey = {}

	local function getComponentDefinition(key) -- 1 equivalent call inferred from this helper
		local value = valuesByKey[key]

		if not value then
			return nil
		end
		if not value.component and value.getLazyComponent then
			value.component = value.getLazyComponent()
		end
		return value
	end

	local function getComponent(p)
		local componentDefinition = getComponentDefinition(p) -- inferred equivalent call
		if not componentDefinition then
			return nil
		end
		return componentDefinition.component
	end

	local function registerComponentDefinition(key, item) -- 1 equivalent call inferred from this helper
		valuesByKey[key] = item
	end

	local function registerComponentDefinitions(items)
		for k, item in items do
			registerComponentDefinition(k, item) -- inferred equivalent call
		end
	end

	local function getRegisteredComponentTypes()
		local registeredComponentTypes = {}
		for registeredComponentType in valuesByKey do
			table.insert(registeredComponentTypes, registeredComponentType)
		end
		table.sort(registeredComponentTypes)
		return registeredComponentTypes
	end

	return {
		getComponent = getComponent,
		getComponentDefinition = getComponentDefinition,
		registerComponentDefinition = registerComponentDefinition,
		registerComponentDefinitions = registerComponentDefinitions,
		getRegisteredComponentTypes = getRegisteredComponentTypes,
	}
end

local sduiComponentRegistry
local function getSduiComponentRegistry()
	if sduiComponentRegistry == nil then
		sduiComponentRegistry = createSduiComponentRegistry()
	end
	return sduiComponentRegistry
end

return getSduiComponentRegistry