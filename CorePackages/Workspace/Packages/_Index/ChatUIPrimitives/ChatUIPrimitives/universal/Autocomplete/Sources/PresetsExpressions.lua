local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)

local AutocompleteTypes = require(script.Parent.Parent.AutocompleteTypes)
local Types = require(ChatUIPrimitives.UniversalMessage.Types)
local createExpressionCatalogResource = require(ChatUIPrimitives.createExpressionCatalogResource)
local escapeRichText = require(ChatUIPrimitives.Utils.escapeRichText)
local getPresetIconRichText = require(ChatUIPrimitives.universal.ContentKinds.Preset.getPresetIconRichText)
local messageDraftFromExpressionContent = require(ChatUIPrimitives.universal.messageDraftFromExpressionContent)

local function resolveMinQueryLength(searchVariant) -- 1 equivalent call inferred from this helper
	local minQueryLength = if searchVariant ~= nil then searchVariant.minQueryLength else nil
	if type(minQueryLength) == "number" and minQueryLength > 0 then
		return minQueryLength
	end
	return 2
end

local function getWordStartRank(lowerText: string, pattern: string): number?
	local start = string.find(lowerText, pattern, 1, true)
	while start ~= nil do
		if start == 1 then
			return 1
		end
		if string.match(string.sub(lowerText, start - 1, start - 1), "%w") == nil then
			return 2
		end
		start = string.find(lowerText, pattern, start + 1, true)
	end
	return nil
end

local function presetText(expressionItem) -- 2 equivalent calls inferred from this helper
	local content = expressionItem.content
	if content.kind ~= "preset" then
		return nil
	end
	return content.text
end

local function buildIndex(catalog)
	if catalog == nil or catalog.status ~= "enabled" then
		return {}
	end

	local lowerTextSet = {}
	local result = {}
	local catalogIndex = 0
	for _, categoryGroup in catalog.categoryGroups do
		for _, category in categoryGroup.categories do
			for _, expressionItem in category.items do
				catalogIndex += 1
				local lowerText = presetText(expressionItem) -- inferred equivalent call
				if lowerText ~= nil and lowerText ~= "" and lowerTextSet[lowerText] ~= true then
					lowerTextSet[lowerText] = true
					table.insert(result, {
						expressionItem = expressionItem,
						catalogIndex = catalogIndex,
						lowerText = string.lower(lowerText),
					})
				end
			end
		end
	end
	return result
end

local function presetDisplayText(p) -- 1 equivalent call inferred from this helper
	local text = presetText(p.expressionItem) -- inferred equivalent call
	if text == nil then
		return ""
	end
	return text
end

local function selectPreset(p)
	local draft = messageDraftFromExpressionContent(p.expressionItem.content)
	if draft == nil then
		return nil
	end
	return {
		kind = "sendDraft",
		draft = draft,
	}
end

local function PresetAutocompleteEntry(props)
	local tokens = Foundation.Hooks.useTokens()
	local presetIconRichText = getPresetIconRichText(tokens.Typography.BodyMedium.FontSize)
	return React.createElement(
		Foundation.View,
		{ tag = "row align-y-center size-full" },
		{
			label = React.createElement(Foundation.Text, {
				tag = "auto-xy text-body-medium content-emphasis",
				Text = `{escapeRichText(props.text)} {presetIconRichText}`,
				RichText = true,
				LayoutOrder = 1,
			}),
		}
	)
end

local function renderPresetEntry(p, _: boolean)
	return React.createElement(PresetAutocompleteEntry, { text = presetDisplayText(p) }) -- inferred equivalent call
end

local function presetChat(data)
	assert(type(data.id) == "string" and data.id ~= "", "AutocompleteSources.presetChat requires an id")
	assert(type(data.catalogResource) == "table", "AutocompleteSources.presetChat requires a catalogResource")
	assert(type(data.getIsAvailable) == "function", "AutocompleteSources.presetChat requires getIsAvailable")

	local catalogResource = data.catalogResource
	local getIsAvailable = data.getIsAvailable
	local minQueryLength = resolveMinQueryLength(data.searchVariant) -- inferred equivalent call

	local flag = false
	local flag2 = false
	local lastCatalog
	local index = {}

	local function updateIndex(catalog) -- 1 equivalent call inferred from this helper
		if flag2 and lastCatalog == catalog then
			return
		end
		flag2 = true
		lastCatalog = catalog
		index = buildIndex(catalog)
	end

	local function matchTrigger(query: string, p: number)
		local replaceFinish = utf8.len(query)
		if replaceFinish == nil or p ~= replaceFinish + 1 or replaceFinish < minQueryLength then
			return nil
		end
		return {
			query = query,
			replaceStart = 1,
			replaceFinish = replaceFinish,
		}
	end

	local function search(text: string)
		if not flag then
			return {}
		end

		local pattern = string.lower(text)
		local list = {}
		for _, entry in index do
			local wordStartRank = getWordStartRank(entry.lowerText, pattern)
			if wordStartRank ~= nil then
				table.insert(list, {
					rank = wordStartRank,
					entry = entry,
				})
			end
		end

		table.sort(list, function(a, b): boolean
			if a.rank ~= b.rank then
				return a.rank < b.rank
			end
			return a.entry.catalogIndex < b.entry.catalogIndex
		end)

		local result = table.create(#list)
		for _, item in list do
			table.insert(result, {
				expressionItem = item.entry.expressionItem,
				catalogIndex = item.entry.catalogIndex,
			})
		end
		return result
	end

	local function subscribe(callback)
		catalogResource.acquire()
		local flag3 = false
		local flag4 = false
		local effect = Signals.createEffect(function(p)
			flag = getIsAvailable(p) == true
			updateIndex(catalogResource.getCatalog(p)) -- inferred equivalent call
			if flag3 or not flag4 then
				flag4 = true
				return
			end
			callback()
		end)
		return function()
			flag3 = true
			effect()
			catalogResource.release()
		end
	end

	return {
		id = data.id,
		matchTrigger = matchTrigger,
		search = search,
		select = selectPreset,
		renderEntry = renderPresetEntry,
		maxResults = data.maxResults,
		subscribe = subscribe,
	}
end

return presetChat