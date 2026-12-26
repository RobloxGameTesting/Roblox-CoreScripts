local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local SduiGameIconPrewarm = require(SduiSharedUtilities.SduiGameIconPrewarm)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)

local FFlagSduiPreloadImageClientHint = require(parent.SharedFlags).FFlagSduiPreloadImageClientHint

local _ = {
	PrewarmIcon = "prewarm_icon",
	PrewarmLargeIcon = "prewarm_large_icon",
	PreloadImage = "preload_image",
}

local dict = {}
dict.prewarm_icon = SduiGameIconPrewarm.prewarmSmallIcons
dict.prewarm_large_icon = SduiGameIconPrewarm.prewarmLargeIcons

local function collectHintsInTemplateTree(items, callback, dict, dict2)
	if type(items) ~= "table" then
		return
	end
	for k, item in items do
		if k == "client_hints" and type(item) == "table" then
			for _, v in item do
				if type(v) == "string" then
					dict[v] = true
				end
			end
		elseif k == "roblox_component" and type(item) == "string" and item ~= "" then
			if not dict2[item] then
				dict2[item] = true
				local items2 = callback(item)
				if items2 ~= nil then
					collectHintsInTemplateTree(items2, callback, dict, dict2)
				end
			end
		elseif type(item) == "table" then
			collectHintsInTemplateTree(item, callback, dict, dict2)
		end
	end
end

local object = setmetatable({}, { __mode = "k" })

local function getHintsDeclaredBy(key, callback)
	if key == nil then
		return {}
	end
	local entry = object[key]
	if entry ~= nil then
		return entry
	end
	local v = {}
	collectHintsInTemplateTree(key, callback, v, {})
	object[key] = v
	return v
end

local function declaresHintWithHandler(knownTemplate, getTemplateForRobloxComponent): boolean -- 1 equivalent call inferred from this helper
	for k in getHintsDeclaredBy(knownTemplate, getTemplateForRobloxComponent) do
		if dict[k] then
			return true
		end
	end
	return false
end

local function anyTemplateDeclaresHintWithHandler(p, getTemplateForRobloxComponent): boolean -- 1 equivalent call inferred from this helper
	for _, knownTemplate in p.getKnownTemplates() do
		if declaresHintWithHandler(knownTemplate, getTemplateForRobloxComponent) then -- inferred equivalent call
			return true
		end
	end
	return false
end

local functions = {}
function functions.preload_image(data)
	local builtConfigs = data.builtConfigs
	if builtConfigs ~= nil then
		require(SduiSharedUtilities.SduiImagePreload).preloadImages(
			builtConfigs,
			data.configKey,
			data.surfaceKey
		)
	end
end

local function runResponseHandlers(p, getTemplateForRobloxComponent)
	local set = {}
	for _, knownTemplate in p.getKnownTemplates() do
		for k in getHintsDeclaredBy(knownTemplate, getTemplateForRobloxComponent) do
			local fn = functions[k]
			if fn and not set[k] then
				set[k] = true
				fn(p)
			end
		end
	end
end

local function attributeHintTo(dict, key: string, componentInputData) -- 2 equivalent calls inferred from this helper
	local list = dict[key]
	if list == nil then
		list = {}
		dict[key] = list
	end
	table.insert(list, componentInputData)
end

local function attributeHintsInInputData(componentInputData, getTemplateForRobloxComponent, set, p)
	if type(componentInputData) ~= "table" then
		return
	end

	local currentSet = set
	local roblox_component = componentInputData.roblox_component
	local template
	if type(roblox_component) == "string" and roblox_component ~= "" then
		template = getTemplateForRobloxComponent(roblox_component)
	end

	if template ~= nil then
		for k in getHintsDeclaredBy(template, getTemplateForRobloxComponent) do
			if dict[k] and not currentSet[k] then
				if currentSet == set then
					currentSet = table.clone(set)
				end
				currentSet[k] = true
				attributeHintTo(p, k, componentInputData) -- inferred equivalent call
			end
		end
	end

	for _, componentInputData2 in componentInputData do
		if type(componentInputData2) == "table" then
			attributeHintsInInputData(componentInputData2, getTemplateForRobloxComponent, currentSet, p)
		end
	end
end

local function runSubtreeHandlers(p, getTemplateForRobloxComponent)
	local v = {}
	for _, pageEntry in p.pageEntries do
		local robloxComponentType = pageEntry.robloxComponentType
		local componentInputData = pageEntry.componentInputData
		if not robloxComponentType or not componentInputData then
			continue
		end
		local set = {}
		local template = getTemplateForRobloxComponent(robloxComponentType)
		if template ~= nil then
			for k in getHintsDeclaredBy(template, getTemplateForRobloxComponent) do
				if dict[k] then
					set[k] = true
					attributeHintTo(v, k, componentInputData) -- inferred equivalent call
				end
			end
		end
		attributeHintsInInputData(componentInputData, getTemplateForRobloxComponent, set, v)
	end

	for k, v2 in v do
		dict[k](v2)
	end
end

local function processClientHints(p)
	local getTemplateForRobloxComponent = p.getTemplateForRobloxComponent
	if getTemplateForRobloxComponent == nil then
		return
	elseif anyTemplateDeclaresHintWithHandler(p, getTemplateForRobloxComponent) then -- inferred equivalent call
		runSubtreeHandlers(p, getTemplateForRobloxComponent)
	end

	if FFlagSduiPreloadImageClientHint then
		runResponseHandlers(p, getTemplateForRobloxComponent)
	end
end

return processClientHints