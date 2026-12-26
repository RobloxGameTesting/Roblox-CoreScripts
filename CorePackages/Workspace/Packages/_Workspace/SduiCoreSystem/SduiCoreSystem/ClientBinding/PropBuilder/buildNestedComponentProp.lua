local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local ServiceContractsProto = require(parent.ServiceContractsProto)
local Signals = require(parent.Signals)

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local PropResultCategory = SduiClientBindingTypes.PropResultCategory
local SduiClientBindingBuilder = require(SduiCoreSystem.ClientBinding.SduiClientBindingBuilder)
local buildConfigForComponent = SduiClientBindingBuilder.buildConfigForComponent
local buildInputsForNestedComponent = require(SduiCoreSystem.ClientBinding.PropBuilder.buildInputsForNestedComponent)
local SduiPropUtils = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiPropUtils)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)
local SduiParseHelpers = require(SduiCoreSystem.SduiParseHelpers)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)

local function buildNestedComponentProp(kind: string, data, p, p2, data2, p3, flag: boolean?)
	local currentComponentType = data2.currentComponentType
	local currentParserName = data2.currentParserName

	if kind == "literal" then
		local templateFromData = SduiPropUtils.resolveTemplateFromData(data, data2)

		local configForComponent = if data.inline_component ~= nil
			then buildConfigForComponent(templateFromData, p2, data2, p3, nil, p)
			else buildConfigForComponent(
				templateFromData,
				Signals.createComputed(function(p4)
					local v = {}
					local success, result = pcall(function()
						buildInputsForNestedComponent(
							p2,
							data.inputs,
							p,
							p4,
							v,
							data2
						)
					end)
					if not success then
						local v2 = {
							message = `Failed to build inputs for nested component: {SduiParseHelpers.stringifyValue(result)}`,
							name = data2.debugName,
							componentType = currentComponentType,
							parserName = currentParserName,
						}
						if FFlagSduiErrorPaths then
							addSduiErrorContextFields(v2, data2.errorContext)
						end
						SduiLogger.reportError(
							SduiErrors.SduiErrorType.FailedToParseProp,
							v2,
							data2.appPage
						)
					end
					return v
				end),
				data2,
				p3,
				nil,
				nil,
				nil,
				if FFlagSduiErrorPaths then data.roblox_component else nil
			)

		return configForComponent, if flag then PropResultCategory.Literal else PropResultCategory.NestedComponentConfig
	elseif kind == "conditional" then
		local conditionalPropValue = SduiPropUtils.generateConditionalPropValue(
			data,
			p,
			data2,
			p3,
			p2,
			buildNestedComponentProp,
			nil,
			not flag
		)
		return conditionalPropValue, PropResultCategory.PropSignal
	end
	error(`Could not build prop. Unknown propDefinitionType: {kind}`)
end

return buildNestedComponentProp