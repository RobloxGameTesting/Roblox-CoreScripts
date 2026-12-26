local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint = require(parent.SharedFlags).EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint
local Types = require(ChatUIPrimitives.UniversalMessage.Types)

local function mapPreset(presetId, text, presetVersion)
	if type(presetId) ~= "string" or presetId == "" or type(text) ~= "string" then
		return nil
	end

	local content = {
		kind = "preset",
		presetId = presetId,
		text = text,
	}
	if type(presetVersion) == "string" then
		content.presetVersion = presetVersion
	end
	return { content = content }
end

local function mapEmoji(data)
	local emoteId = data.emoteId
	if type(emoteId) ~= "string" or emoteId == "" then
		return nil
	end

	local content = {
		kind = "emoji",
		emojiId = emoteId,
	}
	if type(data.unicode) == "string" then
		content.unicode = data.unicode
	end
	if type(data.name) == "string" then
		content.name = data.name
	end
	return { content = content }
end

local function mapContentsItem(data) -- 1 equivalent call inferred from this helper
	if type(data) ~= "table" then
		return nil
	end
	if data.kind == "Preset" then
		return mapPreset(data.presetId, data.text, data.presetVersion)
	end
	if data.kind == "Emoji" then
		return mapEmoji(data)
	end
	return nil
end

local function mapMessageItem(data) -- 1 equivalent call inferred from this helper
	if type(data) ~= "table" then
		return nil
	end
	return mapPreset(data.presetId, data.value, nil)
end

local function mapCategory(category)
	if type(category) ~= "table" then
		return nil
	end
	local categoryId = category.categoryId
	if type(categoryId) ~= "string" or categoryId == "" then
		return nil
	end

	local v = if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then category.contents else category.messages
	if type(v) ~= "table" then
		return nil
	end

	local items = {}
	for _, data in v do
		local item
		if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then
			item = mapContentsItem(data) -- inferred equivalent call
		else
			item = mapMessageItem(data) -- inferred equivalent call
		end

		if item ~= nil then
			table.insert(items, item)
		end
	end
	if #items == 0 then
		return nil
	end

	local state = {
		categoryId = categoryId,
		items = items,
	}
	local name = category.name
	if type(name) == "string" then
		state.name = name
	end
	return state
end

local function mapGroup(categoryGroup)
	if type(categoryGroup) ~= "table" then
		return nil
	end
	local categoryGroupId = categoryGroup.categoryGroupId
	if type(categoryGroupId) ~= "string" or categoryGroupId == "" then
		return nil
	end
	if type(categoryGroup.categories) ~= "table" then
		return nil
	end

	local categories = {}
	for _, category in categoryGroup.categories do
		local mappedCategory = mapCategory(category)
		if mappedCategory ~= nil then
			table.insert(categories, mappedCategory)
		end
	end
	if #categories == 0 then
		return nil
	end

	local state = {
		categoryGroupId = categoryGroupId,
		categories = categories,
	}
	local name = categoryGroup.name
	if type(name) == "string" then
		state.name = name
	end
	local footerText = categoryGroup.footerText
	if type(footerText) == "string" and footerText ~= "" then
		state.footerText = footerText
	end
	return state
end

local function statusFromAccessLevel(kind: string): string? -- 1 equivalent call inferred from this helper
	if kind == "Enabled" then
		return "enabled"
	end
	if kind == "ReadOnly" or kind == "Disabled" then
		return "disabled"
	end
	return nil
end

local function normalizeExpressionCatalog(data)
	if type(data) ~= "table" then
		return nil
	end

	local v
	if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then
		v = data.status
	else
		v = data.accessLevel
	end
	if type(v) ~= "string" then
		return nil
	end
	local status = statusFromAccessLevel(v) -- inferred equivalent call
	if status == nil then
		return nil
	end

	local version = data.version

	if
		not EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint
		and v ~= "Disabled"
		and (type(version) ~= "string" or version == "")
	then
		return nil
	end

	local categoryGroups = {}
	if type(data.categoryGroups) == "table" then
		for _, categoryGroup in data.categoryGroups do
			local mappedGroup = mapGroup(categoryGroup)
			if mappedGroup ~= nil then
				table.insert(categoryGroups, mappedGroup)
			end
		end
	end

	return {
		status = status,
		categoryGroups = categoryGroups,
		version = if type(version) == "string" then version else "",
	}
end

return normalizeExpressionCatalog