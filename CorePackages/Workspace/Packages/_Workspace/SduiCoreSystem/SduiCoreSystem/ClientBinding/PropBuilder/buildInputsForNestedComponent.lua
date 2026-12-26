local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths

local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local SduiPropUtils = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiPropUtils)
local splitDottedPath = require(SduiCoreSystem.ClientBinding.splitDottedPath)

local Signals = require(parent.Signals)

local function buildInputsForNestedComponent(p, items, p2, p3, dict, p4)
	if items then
		for k, item in items do
			if item.kind then
				local kind = item.kind.type
				if kind == "binding_path" then
					local value = item.kind.value
					local result = splitDottedPath(value)
					dict[k] = SduiPropUtils.resolveBindingPathValue(
						p3 or false,
						result,
						p2,
						p,
						nil,
						false,
						p4
					)
				elseif kind == "literal" then
					local value = item.kind.value and item.kind.value.kind and item.kind.value.kind.value
					if value == nil then
						error(`Failed to determine value for nested input arg {k}`)
					end
					dict[k] = value
				elseif kind == "translation" then
					if p4 and p4.resolveLocalizedLiteral then
						dict[k] = p4.resolveLocalizedLiteral(
							item.kind.value,
							if FFlagSduiErrorPaths then p4.errorContext else nil
						)
					end
				elseif kind == "format" then
					local value = item.kind.value
					local formatStringPropValue = SduiPropUtils.generateFormatStringPropValue(
						value,
						p2,
						p4,
						p
					)
					local result = formatStringPropValue(p3 or false)
					dict[k] = result.data
				else
					error(`Unrecognized inputDataType for key {k}`)
				end
			end
		end
	end
end

return buildInputsForNestedComponent