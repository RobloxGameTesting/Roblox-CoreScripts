local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)

local AutocompleteTypes = require(script.Parent.Parent.AutocompleteTypes)
local utf8Range = require(script.Parent.Parent.utf8Range)

local function isWordBoundary(charAt: string): boolean -- 1 equivalent call inferred from this helper
	return charAt == " " or charAt == "\n"
end

local function matchCommandTrigger(value: string, p: number)
	local result = utf8.len(value)
	if result == nil or p < 2 or p > result + 1 then
		return nil
	end

	local v = 1
	for i = p - 1, 1, -1 do
		local charAt = utf8Range.charAt(value, i)
		if charAt == nil then
			return nil
		elseif isWordBoundary(charAt) then -- inferred equivalent call
			v = i + 1
			break
		end
	end
	if v ~= 1 or utf8Range.charAt(value, 1) ~= "/" then
		return nil
	end

	local query = utf8Range.slice(value, 1, p - 1)
	if query == nil or query == "" then
		return nil
	end
	return {
		query = query,
		replaceStart = 1,
		replaceFinish = p - 1,
	}
end

local function buildSortedAliases(getCommandSets, p)
	local lowerTextSet = {}
	local lowerTexts = {}
	for _, getCommandSet in getCommandSets do
		for _, v in getCommandSet(p) do
			if v.autocompleteVisible ~= false then
				for _, text in v.aliases do
					local lowerText = string.lower(text)
					if not lowerTextSet[lowerText] then
						lowerTextSet[lowerText] = true
						table.insert(lowerTexts, lowerText)
					end
				end
			end
		end
	end
	table.sort(lowerTexts)
	return lowerTexts
end

local function searchSortedAliases(sortedAliases, text: string)
	local text2 = string.lower(text)
	local len = #text2
	local start = 1
	local v = #sortedAliases + 1
	while start < v do
		local v2 = (start + v) // 2
		if text2 > sortedAliases[v2] then
			start = v2 + 1
		else
			v = v2
		end
	end

	local texts = {}
	for i = start, #sortedAliases do
		local sortedAlias = sortedAliases[i]
		if string.sub(sortedAlias, 1, len) ~= text2 then
			break
		end
		table.insert(texts, sortedAlias)
	end
	return texts
end

local function selectCommand(text: string)
	return {
		kind = "insert",
		text = text,
	}
end

local function renderCommandEntry(text: string, _: boolean)
	return React.createElement(
		Foundation.View,
		{ tag = "row align-y-center size-full" },
		{
			alias = React.createElement(Foundation.Text, {
				tag = "auto-xy text-body-medium content-emphasis",
				Text = text,
				LayoutOrder = 1,
			}),
		}
	)
end

local function commands(data)
	assert(type(data.id) == "string" and data.id ~= "", "AutocompleteSources.commands requires an id")
	assert(type(data.getCommandSets) == "table", "AutocompleteSources.commands requires getCommandSets")

	local getCommandSets = data.getCommandSets
	local sortedAliases = {}

	local function search(text: string)
		return searchSortedAliases(sortedAliases, text)
	end

	local function subscribe(callback)
		local flag = false
		local flag2 = false
		local effect = Signals.createEffect(function(p)
			sortedAliases = buildSortedAliases(getCommandSets, p)
			if flag or not flag2 then
				flag2 = true
				return
			end
			callback()
		end)
		return function()
			flag = true
			effect()
		end
	end

	return {
		id = data.id,
		matchTrigger = matchCommandTrigger,
		search = search,
		select = selectCommand,
		renderEntry = renderCommandEntry,
		maxResults = data.maxResults,
		subscribe = subscribe,
	}
end

return commands