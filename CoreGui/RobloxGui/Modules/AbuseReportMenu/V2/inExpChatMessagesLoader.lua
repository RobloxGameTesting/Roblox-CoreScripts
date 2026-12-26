local CorePackages = game:GetService("CorePackages")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")

local ExpChat = require(CorePackages.Workspace.Packages.ExpChat)
local ExpChatShared = require(CorePackages.Workspace.Packages.ExpChatShared)
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local Promise = require(CorePackages.Packages.Promise)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local ExpChatMessageHelpers = require(script.Parent.ExpChatMessageHelpers)
local enrichMissingUsernames = require(script.Parent.inExpChatMessagesLoaderUsernameEnrichment).enrichMissingUsernames

local ChannelTabDisplayLabel = ExpChatShared.ChannelTabDisplayLabel
local GetChannelTabsStore = ExpChat.Stores.GetChannelTabsStore

local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore
local FFlagExpChatUseSharedChannelTabDisplayLabel = SharedFlags.FFlagExpChatUseSharedChannelTabDisplayLabel

local localization = Localization.new(LocalizationService.RobloxLocaleId)

local function getLocalizedChannelTabLabels()
	local localizationKeys = ChannelTabDisplayLabel.LocalizationKeys
	return {
		yourServer = localization:Format(localizationKeys.yourServer),
		moreServers = localization:Format(localizationKeys.moreServers),
		friends = localization:Format(localizationKeys.friends),
		system = localization:Format(localizationKeys.system),
		team = localization:Format(localizationKeys.team),
	}
end

return {
	type = "groupedListItem",
	fetch = function(_)
		local store = ExpChatShared.context.store
		if not store then
			return Promise.resolve({})
		end

		local state = store:getState()

		local messagesStore = ExpChatShared.context.messagesStore
		if not messagesStore then
			return Promise.resolve({})
		end
		local v = messagesStore.getByMessageId(false) or {}
		local windowMessagesInOrder = messagesStore.getWindowMessagesInOrder(false) or {}
		local windowMessagesInOrder2 = messagesStore.getWindowMessagesInOrderByTabId(false) or {}

		local translator = ExpChatShared.context.translator

		if not ExpChatMessageHelpers.areChannelTabsEnabled() then
			local list = {}
			local list2 = {}

			for _, v2 in ipairs(windowMessagesInOrder) do
				local entry = v[v2]
				if entry then
					if entry.textChannel then
						table.insert(list, v2)
					else
						table.insert(list2, v2)
					end
				end
			end

			local list3 = {}

			local items = ExpChatMessageHelpers.collectItems(v, list)
			ExpChatMessageHelpers.annotateWhisperItems(
				items,
				v,
				localization:Format("Feature.ReportAbuse.Label.SentPrivately")
			)
			if #items > 0 then
				table.insert(list3, {
					id = ExpChatMessageHelpers.CHANNEL_GENERAL,
					label = localization:Format(
						if FFlagExpChatUseSharedChannelTabDisplayLabel then ChannelTabDisplayLabel.LocalizationKeys.yourServer else "CoreScripts.TextChat.ChannelTabs.Here"
					),

					items = items,
				})
			end

			local items2 = ExpChatMessageHelpers.collectItems(v, list2)
			if #items2 > 0 then
				table.insert(list3, {
					id = ExpChatMessageHelpers.CHANNEL_GLOBAL,
					label = localization:Format("CoreScripts.TextChat.ChannelTabs.Global2"),
					items = items2,
				})
			end

			return enrichMissingUsernames(list3)
		end

		local allTextChannels = state.TextChannels and state.TextChannels.allTextChannels or {}

		local allChannelTabs = GetChannelTabsStore(false).getChannelTabsState(false).allChannelTabs

		local localizedChannelTabLabels
		if FFlagExpChatUseSharedChannelTabDisplayLabel then
			localizedChannelTabLabels = getLocalizedChannelTabLabels()
		end

		local dict = {}
		local list = {}
		for id, v2 in pairs(windowMessagesInOrder2) do
			local items = ExpChatMessageHelpers.collectItems(v, v2)
			if #items > 0 then
				local label

				if FFlagExpChatUseSharedChannelTabDisplayLabel then
					local kind

					if FFlagExpChatUseChannelTabsStore then
						local allChannelTab = allChannelTabs[id]
						kind = if allChannelTab then allChannelTab.type else nil
					else
						local allChannelTabs2 = state.ChannelTabs and state.ChannelTabs.allChannelTabs
						local allChannelTab = allChannelTabs2 and allChannelTabs2[id]
						kind = if allChannelTab then allChannelTab.Type else nil
					end

					if kind then
						label = ChannelTabDisplayLabel.getDisplayLabel(
							kind,
							id,
							allTextChannels[id],
							Players.LocalPlayer,
							localizedChannelTabLabels
						)
					else
						label = id
					end
				else
					label = ExpChatMessageHelpers.localizeString(
						translator,
						ExpChatMessageHelpers.formatChannelLabel(id, allTextChannels[id])
					)
				end
				table.insert(list, id)
				dict[id] = {
					id = id,
					label = label,
					items = items,
				}
			end
		end

		table.sort(list, function(a, b): boolean
			local allChannelTab = allChannelTabs[a]
			local allChannelTab2 = allChannelTabs[b]
			if allChannelTab and allChannelTab2 then
				return allChannelTab.tabIndex < allChannelTab2.tabIndex
			end
			if allChannelTab then
				return true
			end
			if allChannelTab2 then
				return false
			end
			if a == ExpChatMessageHelpers.CHANNEL_GENERAL then
				return true
			end
			if b == ExpChatMessageHelpers.CHANNEL_GENERAL then
				return false
			end
			return a < b
		end)

		local list2 = {}
		for _, item in ipairs(list) do
			table.insert(list2, dict[item])
		end

		return enrichMissingUsernames(list2)
	end,
}