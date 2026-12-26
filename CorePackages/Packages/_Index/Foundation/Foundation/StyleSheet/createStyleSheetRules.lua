local parent = script.Parent
local Foundation = script:FindFirstAncestor("Foundation")
local foundationParent = Foundation.Parent
local React = require(foundationParent.React)
local StyleRule = require(parent.StyleRule)
local Types = require(parent.Rules.Types)

local ColorMode = require(Foundation.Enums.ColorMode)
local Device = require(Foundation.Enums.Device)
local Flags = require(Foundation.Utility.Flags)
local getOverrideAttributes = require(parent.getOverrideAttributes)
local scaleValue = require(Foundation.Utility.scaleValue)

local function insertRule(styleSheetRules, data, p: string)
	local properties = data.properties

	local text = "." .. p
	local text2 = if data.modifier ~= nil then ":" .. data.modifier else ""
	local text3 = if data.pseudo ~= nil then " ::" .. data.pseudo else ""
	local selector = text .. text2 .. text3
	if data.pseudoName ~= nil then
		selector ..= " #" .. data.pseudoName
	end

	if data.pseudo ~= nil and data.pseudoName == nil then
		selector ..= ", " .. text .. text2 .. " > " .. data.pseudo
	end

	table.insert(
		styleSheetRules,
		React.createElement(StyleRule, {
			key = selector,
			Priority = data.priority,
			Selector = selector,
			properties = properties,
		})
	)
end

local function updateRuleAttributes(instance, attributes, byName, value: number?, byName2)
	attributes = attributes or {}
	local v = if Flags.FoundationDisableTokenScaling then 1 else value or 1

	for _, attribute in attributes do
		local v2 = if byName2 then byName2[attribute.name] else nil
		local v3 = if v2 ~= nil then v2 else attribute.value
		local scaledValue = scaleValue(v3, v)
		if byName[attribute.name] ~= scaledValue then
			instance:SetAttribute(attribute.name, scaledValue)
			byName[attribute.name] = scaledValue
		end
	end
end

local function createStyleSheetRules(dict, items, instance, p, value: number?, p2)
	local styleSheetRules = {}

	for k, _ in items do
		local data = dict[k]

		if data == nil then
			continue
		end

		if instance and p then
			updateRuleAttributes(instance, data.attributes, p, value, p2)
		end
		insertRule(styleSheetRules, data, k)

		if data.children then
			for _, child in data.children do
				if instance and p then
					updateRuleAttributes(
						instance,
						child.attributes,
						p,
						value,
						p2
					)
				end
				insertRule(styleSheetRules, child, child.tag)
			end
		end
	end

	return styleSheetRules
end

return createStyleSheetRules