local Package = script.Parent.Parent
local ColorMode = require(Package.Enums.ColorMode)
local Device = require(Package.Enums.Device)
local ThemeName = require(Package.Enums.ThemeName)
local Tokens = require(Package.Providers.Style.Tokens)
local Types = require(script.Parent.Rules.Types)

local Flags = require(Package.Utility.Flags)
local devAssert = require(Package.Utility.devAssert)
local getGeneratedRules = require(Package.Utility.getGeneratedRules)
local getMainGui = require(Package.Utility.getMainGui)
local getOverrideAttributes = require(script.Parent.getOverrideAttributes)
local scaleValue = require(Package.Utility.scaleValue)

local HttpService = game:GetService("HttpService")
local folder = Instance.new("Folder")
folder.Name = "FoundationStyleSheets" .. HttpService:GenerateGUID(false)

local mainGui = getMainGui()
devAssert(mainGui ~= nil, "MainGui not found")
folder.Parent = mainGui

local styleSheets = {}

local set = {}
local flag = false

local function createStyleSheet(colorMode, device, scale: number?, tokenOverrides, themeName)
	local device2 = device or Device.Desktop
	local scale2 = scale or 1
	local themeName2 = themeName or ThemeName.Default
	local styleSheet = Instance.new("StyleSheet")
	local text = `{themeName2}-`
	if tokenOverrides ~= nil then
		styleSheet.Name = `{text}{colorMode}-{device2}-{scale2}-{tostring(tokenOverrides)}`
	else
		styleSheet.Name = `{text}{colorMode}-{device2}-{scale2}`
	end
	styleSheet.Parent = folder
	return {
		themeName = themeName2,
		colorMode = colorMode,
		device = device2,
		scale = scale2,
		tokenOverrides = tokenOverrides,
		overrideAttributes = getOverrideAttributes(themeName2, colorMode, device2, tokenOverrides),
		instance = styleSheet,
		tags = {},
		rules = getGeneratedRules(themeName2, colorMode, device2),
		attributes = {},
		refCount = 0,
	}
end

local function createStyleRule(data, p: string)
	local text = "." .. p
	local text2 = if data.modifier ~= nil then ":" .. data.modifier else ""
	local text3 = if data.pseudo ~= nil then " ::" .. data.pseudo else ""
	local text4 = text .. text2 .. text3
	if data.pseudoName ~= nil then
		text4 ..= " #" .. data.pseudoName
	end

	if data.pseudo ~= nil and data.pseudoName == nil then
		text4 ..= ", " .. text .. text2 .. " > " .. data.pseudo
	end

	local styleRule = Instance.new("StyleRule")
	styleRule.Name = text4
	styleRule.Priority = data.priority or 1
	styleRule.Selector = text4
	styleRule:SetProperties(data.properties)
	return styleRule
end

local function applyAttributes(node, attributes)
	if not attributes then
		return
	end

	for _, attribute in attributes do
		if node.attributes[attribute.name] then
			continue
		end

		local overrideAttribute = node.overrideAttributes[attribute.name]
		local v = if overrideAttribute ~= nil then overrideAttribute else attribute.value
		local v2 = if Flags.FoundationDisableTokenScaling then v else scaleValue(v, node.scale)
		node.attributes[attribute.name] = true
		node.instance:SetAttribute(attribute.name, v2)
	end
end

local function addRegisteredStyleSheetTags(styleSheet, items)
	for _, item in items do
		if styleSheet.tags[item] then
			continue
		end
		local rule = styleSheet.rules[item]
		if not rule then
			continue
		end

		createStyleRule(rule, item).Parent = styleSheet.instance
		applyAttributes(styleSheet, rule.attributes)
		if rule.children then
			for _, child in rule.children do
				createStyleRule(child, child.tag).Parent = styleSheet.instance
				applyAttributes(styleSheet, child.attributes)
			end
		end
		styleSheet.tags[item] = true
	end
end

local function resolveStyleSheet(colorMode, p, value: number?, tokenOverrides, p2)
	local device = p or Device.Desktop
	local scale = value or 1
	local themeName = p2 or ThemeName.Default

	for k, styleSheet in styleSheets do
		if
			styleSheet.themeName == themeName
			and styleSheet.colorMode == colorMode
			and styleSheet.device == device
			and styleSheet.scale == scale
			and styleSheet.tokenOverrides == tokenOverrides
		then
			set[k] = nil
			return k
		end
	end
	local styleSheet = createStyleSheet(colorMode, device, scale, tokenOverrides, themeName)
	styleSheets[styleSheet.instance] = styleSheet
	return styleSheet.instance
end

local function addStyleTags(key, items)
	local styleSheet = styleSheets[key]
	if not styleSheet then
		error("StyleSheet not found in registry")
	end
	addRegisteredStyleSheetTags(styleSheet, items)
end

local function destroyStyleSheet(instance) -- 1 equivalent call inferred from this helper
	local styleSheet = styleSheets[instance]
	if styleSheet == nil or styleSheet.refCount > 0 then
		return
	end
	styleSheets[instance] = nil
	instance:Destroy()
end

local function flushPendingCleanup()
	flag = false
	for k in set do
		set[k] = nil
		destroyStyleSheet(k) -- inferred equivalent call
	end
end

local function scheduleCleanup(key) -- 1 equivalent call inferred from this helper
	set[key] = true
	if flag then
		return
	end
	flag = true
	task.delay(5, flushPendingCleanup)
end

local function acquireStyleSheet(styleSheet) -- 1 equivalent call inferred from this helper
	local styleSheet2 = styleSheets[styleSheet]
	if styleSheet2 == nil then
		return
	end
	styleSheet2.refCount += 1

	set[styleSheet] = nil
end

local function releaseStyleSheet(key)
	local styleSheet = styleSheets[key]
	if styleSheet == nil or styleSheet.refCount == 0 then
		return
	end
	styleSheet.refCount -= 1
	if styleSheet.refCount == 0 then
		scheduleCleanup(key) -- inferred equivalent call
	end
end

local function getStyleSheet(colorMode, p, value: number?, tokenOverrides, p2)
	local styleSheet = resolveStyleSheet(colorMode, p, value, tokenOverrides, p2)
	acquireStyleSheet(styleSheet) -- inferred equivalent call
	return styleSheet
end

return {
	resolveStyleSheet = resolveStyleSheet,
	getStyleSheet = getStyleSheet,
	addStyleTags = addStyleTags,
	acquireStyleSheet = acquireStyleSheet,
	releaseStyleSheet = releaseStyleSheet,
	flushPendingCleanup = flushPendingCleanup,
}