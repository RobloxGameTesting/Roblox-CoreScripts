local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local Signals = require(parent.Signals)

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local PropResultCategory = require(SduiCoreSystem.ClientBinding.PropResultCategory)

local function getComponentConfigProp(data, key: string, p)
	local propSignal = if data.propSignals then data.propSignals[key] else nil
	if propSignal ~= nil then
		local result = propSignal(p)
		local data2 = if result ~= nil then result.data else nil
		local nestedComponentConfigListPropSignalNames = data.nestedComponentConfigListPropSignalNames
		if nestedComponentConfigListPropSignalNames ~= nil and nestedComponentConfigListPropSignalNames[key] then
			return data2, PropResultCategory.NestedComponentConfigListPropSignal
		end
		return data2, PropResultCategory.PropSignal
	end

	local nestedComponentConfig = if data.nestedComponentConfigs then data.nestedComponentConfigs[key] else nil
	if nestedComponentConfig ~= nil then
		return nestedComponentConfig, PropResultCategory.NestedComponentConfig
	end

	local props = data.props
	if props ~= nil and props[key] ~= nil then
		return props[key], PropResultCategory.Literal
	end

	return nil, nil
end

return getComponentConfigProp