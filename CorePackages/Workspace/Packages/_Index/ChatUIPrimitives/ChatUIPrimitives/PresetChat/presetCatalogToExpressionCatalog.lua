local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint = require(parent.SharedFlags).EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint
local Types = require(script.Parent.Types)
local Types2 = require(script.Parent.Parent.UniversalMessage.Types)
local presetMessageToContent = require(script.Parent.presetMessageToContent)

local function accessLevelToStatus(accessLevel): string -- 1 equivalent call inferred from this helper
	if accessLevel == "Enabled" then
		return "enabled"
	end
	return "disabled"
end

local function presetCategoryToExpressionCategory(category)
	local v = if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then category.contents else category.messages

	local items = {}

	for _, v2 in v do
		local item = presetMessageToContent.presetMessageToExpressionItem(v2)
		if item ~= nil then
			table.insert(items, item)
		end
	end
	return {
		categoryId = category.categoryId,
		name = category.name,
		items = items,
	}
end

local function presetCategoryGroupToExpressionGroup(categoryGroup)
	local categories = {}
	for _, category in categoryGroup.categories do
		table.insert(categories, presetCategoryToExpressionCategory(category))
	end
	return {
		categoryGroupId = categoryGroup.categoryGroupId,
		name = categoryGroup.name,
		categories = categories,
	}
end

local function presetCatalogToExpressionCatalog(data)
	local categoryGroups = {}
	for _, categoryGroup in data.categoryGroups do
		table.insert(categoryGroups, presetCategoryGroupToExpressionGroup(categoryGroup))
	end
	return {
		status = accessLevelToStatus(data.accessLevel), -- inferred equivalent call
		categoryGroups = categoryGroups,
		version = data.version,
	}
end

return presetCatalogToExpressionCatalog