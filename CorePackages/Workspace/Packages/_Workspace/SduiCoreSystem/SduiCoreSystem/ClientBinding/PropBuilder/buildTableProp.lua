local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local Signals = require(parent.Signals)

local SduiClientBindingBuilder = require(SduiCoreSystem.ClientBinding.SduiClientBindingBuilder)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local PropResultCategory = SduiClientBindingTypes.PropResultCategory
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiDataBindingContentType = require(SduiCoreSystem.ClientBinding.SduiDataBindingContentType)
local SduiPropUtils = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiPropUtils)

local function buildTableProp(kind: string, p, p2, p3, p4, p5, callback)
	if kind == "literal" then
		local tablePropSignalValue = SduiPropUtils.generateTablePropSignalValue(
			p,
			p2,
			p4,
			p5,
			p3,
			SduiClientBindingBuilder.buildPropTable,
			callback
		)
		return tablePropSignalValue, PropResultCategory.PropSignal
	elseif kind == "binding_path" then
		local function evaluatePropTable(p, p6)
			local propTable, v, v2 = SduiClientBindingBuilder.buildPropTable(
				p,
				p2,
				p3,
				p4,
				p5
			)

			return SduiPropUtils.resolveTablePropValue(
				p6,
				propTable,
				v,
				v2,
				p2,
				p4,
				p5,
				p3,
				SduiClientBindingBuilder.buildPropTable
			)
		end
		local dynamicBindingPropValue = SduiPropUtils.generateDynamicBindingPropValue(
			p,
			p2,
			p4,
			p3,
			evaluatePropTable
		)
		return dynamicBindingPropValue, PropResultCategory.PropSignal
	elseif kind == "conditional" then
		local conditionalPropValue = SduiPropUtils.generateConditionalPropValue(
			p,
			p2,
			p4,
			p5,
			p3,
			buildTableProp,
			callback
		)
		return conditionalPropValue, PropResultCategory.PropSignal
	end
	return nil, PropResultCategory.Failed
end

return buildTableProp