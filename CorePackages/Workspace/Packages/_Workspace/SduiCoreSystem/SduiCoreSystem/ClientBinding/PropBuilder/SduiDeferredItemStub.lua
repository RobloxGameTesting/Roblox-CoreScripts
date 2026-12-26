local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local Signals = require(parent.Signals)

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local SduiClientBindingBuilder = require(SduiCoreSystem.ClientBinding.SduiClientBindingBuilder)
local SduiLogger = require(SduiCoreSystem.SduiLogger)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)
local SduiParseHelpers = require(SduiCoreSystem.SduiParseHelpers)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)

local FFlagSduiPreloadImageClientHint = require(parent.SharedFlags).FFlagSduiPreloadImageClientHint

local SduiConfigTraits =
	if FFlagSduiPreloadImageClientHint then require(SduiCoreSystem.ClientBinding.SduiConfigTraits) else nil

local buildConfigForComponent = SduiClientBindingBuilder.buildConfigForComponent

local function makeStub(p, p2, p3, p4, p5, data, p6: string?, p7: string?)
	local self = setmetatable(
		{ isBlank = false },
		{
			__index = function(self, key: string)
				setmetatable(self, nil)

				local success, result = pcall(
					buildConfigForComponent,
					p,
					p2,
					p3,
					p4,
					nil,
					p5,
					self,
					if FFlagSduiErrorPaths then p6 else nil,
					if FFlagSduiErrorPaths then p7 else nil
				)

				if not success then
					local v = {
						message = `Failed to materialize deferred list item: {SduiParseHelpers.stringifyValue(result)}`,
						name = data.name,
						componentType = data.componentType,
						parserName = data.parserName,
					}
					if FFlagSduiErrorPaths then
						addSduiErrorContextFields(v, self.errorContext or data.nodeContext)
					end
					SduiLogger.reportError(
						SduiErrors.SduiErrorType.FailedToParseProp,
						v,
						data.appPage
					)
					return nil
				end

				return self[key]
			end,
		}
	)

	if FFlagSduiPreloadImageClientHint then
		SduiConfigTraits.stampTraits(self, p)
	end

	return self
end

return { makeStub = makeStub }