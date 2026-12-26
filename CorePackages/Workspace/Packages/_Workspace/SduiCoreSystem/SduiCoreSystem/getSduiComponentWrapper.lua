local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local parent = SduiCoreSystem.Parent
local React = require(parent.React)

local SduiComponent = require(SduiCoreSystem.SduiComponent)
local SduiFastPathComponent = require(SduiCoreSystem.SduiFastPathComponent)
local createSduiClientBindingWrappers = require(SduiCoreSystem.ClientBinding.createSduiClientBindingWrappers)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)

local sduiClientBindingWrappers

local function getSduiComponentWrapper(data)
	if data and data.__isClientBinding then
		if data.propSignals or data.isComponentFilteredSignal ~= nil or data._requiresDataBinding == true then
			return sduiClientBindingWrappers.SduiDataBindingWrapper
		end

		return sduiClientBindingWrappers.SduiClientBindingThinWrapper
	end
	if
		data
		and data.__processed
		and data.conditionalProps == nil
		and data.children == nil
		and (data.templateKey == nil or data.templateKey == "NONE")
	then
		return SduiFastPathComponent
	end

	return SduiComponent
end

sduiClientBindingWrappers = createSduiClientBindingWrappers(getSduiComponentWrapper)

return getSduiComponentWrapper