local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local SduiErrorType = SduiErrors.SduiErrorType
local SduiParseHelpers = require(SduiCoreSystem.SduiParseHelpers)
local SduiBuilderProcessingPhase = SduiBuilderTypes.SduiBuilderProcessingPhase

local SduiCompat = require(parent.SduiCompat)
local ServerBindingPropMap = SduiCompat.ServerBindingPropMap

local function parseProps(componentType, items, name: string, data, p, fn, p2)
	if not items then
		return
	end
	assert(items, "props must exist")

	local v = fn or data.componentDefinitions:getPropParsers(componentType)

	if not v then
		return
	end
	assert(v, "componentInterface must exist")

	for propName, item in items do
		local fn2 = v[propName]
		if
			not (
				fn2
				and (
					p2 ~= SduiBuilderProcessingPhase.Render
					or data.componentDefinitions:doesParserRequireRenderContext(fn2)
				)
			)
		then
			continue
		end

		local success, result = pcall(function()
			if typeof(fn2) == "table" then
				if typeof(item) ~= "table" then
					error({ message = `Invalid input {typeof(item)} for prop. Expected table` })
				end

				local keys
				for k, _ in item do
					local serverBindingProp = ServerBindingPropMap[k]
					if serverBindingProp then
						keys = keys or {}
						keys[k] = serverBindingProp
					end
				end
				if keys then
					for k, key in keys do
						item[key] = item[k]
					end
				end

				parseProps(
					componentType,
					item,
					name,
					data,
					p,
					fn2,
					p2
				)
				return item
			end
			if item == "NULL_PROP" then
				return React.None
			end
			return fn2(item, data, p, p2)
		end)

		if not success then
			data.dependencies.logger.reportError(
				SduiErrorType.FailedToParseProp,
				Cryo.Dictionary.union(
					{
						name = name,
						componentType = componentType,
						propName = propName,
						value = SduiParseHelpers.stringifyValue(item),
					},
					if typeof(result) == "table" then result elseif typeof(result) == "string" then {
						message = result,
					} else {}
				),
				data.appPage
			)

			if typeof(result) == "table" then
				if result.overrideValue then
					items[propName] = result.overrideValue
				else
					items[propName] = nil
				end
			end
		elseif result == React.None then
			items[propName] = nil
		else
			items[propName] = result
		end
	end
end
return parseProps