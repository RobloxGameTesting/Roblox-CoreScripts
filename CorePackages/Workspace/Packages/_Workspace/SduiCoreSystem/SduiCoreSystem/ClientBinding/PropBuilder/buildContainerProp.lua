local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local Signals = require(parent.Signals)

local buildRepeatedProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildRepeatedProp)
local buildTableProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildTableProp)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local PropResultCategory = SduiClientBindingTypes.PropResultCategory

local function isArrayLike(array): boolean -- 1 equivalent call inferred from this helper
	local len = #array
	return len > 0 and next(array, len) == nil
end

local function buildContainerProp(_, array, p, p2, p3, p4)
	if next(array) == nil then
		return array, PropResultCategory.Literal
	elseif isArrayLike(array) then -- inferred equivalent call
		return buildRepeatedProp(
			"literal",
			{ array = array },
			p,
			p2,
			p3,
			p4
		)
	end

	return buildTableProp(
		"literal",
		array,
		p,
		p2,
		p3,
		p4
	)
end

return buildContainerProp