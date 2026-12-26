local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local Signals = require(parent.Signals)

local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local PropResultCategory = SduiClientBindingTypes.PropResultCategory
local buildDefaultProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildDefaultProp)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiDataBindingContentType = require(SduiCoreSystem.ClientBinding.SduiDataBindingContentType)
local SduiPropUtils = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiPropUtils)
local SduiClientBindingParsers = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiClientBindingParsers)

local function buildStringProp(kind: string, p, p2, p3, p4, p5, callback)
	local fn = callback or SduiClientBindingParsers.parseToString
	if kind == "translation" then
		local localizedLiteral = p4.resolveLocalizedLiteral(
			p,
			if FFlagSduiErrorPaths then p4.errorContext else nil
		)
		if localizedLiteral then
			local v = if fn then fn(localizedLiteral) else localizedLiteral
			return v, PropResultCategory.Literal
		end
		return nil, PropResultCategory.Failed
	end

	if kind == "format" then
		local formatStringPropValue = SduiPropUtils.generateFormatStringPropValue(
			p,
			p2,
			p4,
			p3,
			fn
		)
		return formatStringPropValue, PropResultCategory.PropSignal
	end
	local defaultProp, v = buildDefaultProp(
		kind,
		p,
		p2,
		p3,
		p4,
		p5,
		fn,
		buildStringProp
	)
	return defaultProp, v
end

return buildStringProp