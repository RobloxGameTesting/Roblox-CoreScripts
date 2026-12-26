local HttpService = game:GetService("HttpService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatShared = require(parent.ExpChatShared)

local EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint = require(parent.SharedFlags).EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint

local ExpChatOpenExpressionTrayExperimentation = require(parent.SocialExperiments).ExpChatOpenExpressionTrayExperimentation
local Constants = require(ExpChat.PresetChat.Constants)
local createPresetChatStore = require(ExpChat.Stores.GetPresetChatStore.createPresetChatStore)

local FFlagExpChatOpenExpressionTrayExposure = require(ExpChat.Flags.FFlagExpChatOpenExpressionTrayExposure)
local FFlagExpChatPresetTrayDismissAnalytics = require(ExpChat.Flags.FFlagExpChatPresetTrayDismissAnalytics)
local emojiUnicodeToId = require(ExpChat.PresetChat.emojiUnicodeToId)

local function buildPresetTrayItems(categoryGroups, presetClickCounts, viewedGroupIds)
	local presetTrayItems = {}
	for _, categoryGroup in categoryGroups do
		if FFlagExpChatPresetTrayDismissAnalytics and not viewedGroupIds[categoryGroup.categoryGroupId] then
			continue
		end
		for _, category in categoryGroup.categories do
			local name = category.name or category.categoryId

			for i, v in if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then category.contents else category.messages do
				if FFlagExpChatPresetTrayDismissAnalytics then
					local preset_id
					if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint and v.kind == "Emoji" then
						preset_id = emojiUnicodeToId(v.unicode)
					else
						preset_id = v.presetId
					end
					table.insert(presetTrayItems, {
						category = name,
						tab = categoryGroup.name or categoryGroup.categoryGroupId,
						preset_id = preset_id,
						index = i - 1,
						click = math.min(presetClickCounts[preset_id] or 0, 1),
					})
				elseif EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint and v.kind == "Emoji" then
					table.insert(presetTrayItems, {
						category = name,
						emote_id = v.emoteId,
						index = i - 1,
						click = presetClickCounts[v.emoteId] or 0,
					})
				else
					table.insert(presetTrayItems, {
						category = name,
						preset_id = v.presetId,
						index = i - 1,
						click = presetClickCounts[v.presetId] or 0,
					})
				end
			end
		end
	end

	return presetTrayItems
end

local function setIsPresetTrayOpen(data, isTrayOpen: boolean)
	local isTrayOpen2 = data.getIsTrayOpen(false)
	if isTrayOpen == isTrayOpen2 then
		return
	end

	if FFlagExpChatPresetTrayDismissAnalytics and isTrayOpen then
		data.setPresetClickCounts({})
		data.setViewedGroupIds({})
	end

	data.setIsTrayOpen(isTrayOpen)

	if FFlagExpChatOpenExpressionTrayExposure and isTrayOpen then
		ExpChatOpenExpressionTrayExperimentation.logExposure()
	end

	if isTrayOpen then
		ExpChatShared.Analytics:TelemetryLogEvent(ExpChatShared.Analytics.ExpChatPresetActionConfig, {
			event_type = Constants.Analytics.EventTypes.Show,
			component = Constants.Analytics.Components.PresetTray,
		}, ExpChatShared.Analytics.DefaultStandardizedFields)
	else
		ExpChatShared.Analytics:TelemetryLogEvent(ExpChatShared.Analytics.ExpChatPresetActionConfig, {
			event_type = Constants.Analytics.EventTypes.Dismiss,
			component = Constants.Analytics.Components.PresetTray,
			preset_items = HttpService:JSONEncode(
				buildPresetTrayItems(
					data.getCategoryGroups(false),
					data.getPresetClickCounts(false),
					data.getViewedGroupIds(false)
				)
			),
		}, ExpChatShared.Analytics.DefaultStandardizedFields)
	end
end

return setIsPresetTrayOpen