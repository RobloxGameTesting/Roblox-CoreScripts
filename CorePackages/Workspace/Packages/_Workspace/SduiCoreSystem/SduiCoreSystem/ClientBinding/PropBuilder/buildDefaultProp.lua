local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local parent = SduiCoreSystem.Parent
local Signals = require(parent.Signals)

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local PropResultCategory = SduiClientBindingTypes.PropResultCategory
local SduiPropUtils = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiPropUtils)

local function buildDefaultProp(kind: string, p, p2, p3, p4, p5, callback, p6)
	if kind == "literal" then
		local staticPropValue = SduiPropUtils.generateStaticPropValue(p, callback)
		return staticPropValue, PropResultCategory.Literal
	elseif kind == "token" then
		local tokenBindingPropValue = SduiPropUtils.generateTokenBindingPropValue(p, p4, callback)
		return tokenBindingPropValue, PropResultCategory.PropSignal
	elseif kind == "binding_path" then
		local dynamicBindingPropValue = SduiPropUtils.generateDynamicBindingPropValue(
			p,
			p2,
			p4,
			p3,
			callback
		)
		return dynamicBindingPropValue, PropResultCategory.PropSignal
	elseif kind == "conditional" then
		local conditionalPropValue = SduiPropUtils.generateConditionalPropValue(
			p,
			p2,
			p4,
			p5,
			p3,
			p6 or buildDefaultProp,
			callback
		)
		return conditionalPropValue, PropResultCategory.PropSignal
	end
	return nil, PropResultCategory.Failed
end

return buildDefaultProp