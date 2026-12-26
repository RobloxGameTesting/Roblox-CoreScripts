local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Array = require(parent.LuauPolyfill).Array

local useLocalization = require(parent.Localization).Hooks.useLocalization
local UserProfile = require(parent.DataHydration.UserProfile)
local ShareSheetConstants = require(ShareSheet.ShareSheetConstants)
local formatPeoplePickerUserInfo = require(ShareSheet.Utils.formatPeoplePickerUserInfo)
local matchesQuery = require(ShareSheet.Utils.matchesQuery)
local Recipient = require(ShareSheet.Recipients.Recipient)

local Players = game:GetService("Players")

local function getUserInfoResult(kind: string?) -- 2 equivalent calls inferred from this helper
	return if kind ~= nil and kind ~= "" then UserProfile.getAndFetchUserInfo(kind) else nil
end

local function readUserInfo(p, userId) -- 2 equivalent calls inferred from this helper
	if p == nil then
		return nil, false
	end
	return p.info(userId), p.status(userId) == "NotReady"
end

local function getRowUserIds(recipient, userId: string) -- 2 equivalent calls inferred from this helper
	local participantIds = Recipient.getParticipantIds(recipient, userId)
	return participantIds[1] or userId, participantIds[2]
end

local function filterRecipientsByQuery(
	recipients,
	filterQuery: string,
	displayNamesByConversationId,
	descriptionsByConversationId
)
	if filterQuery == "" then
		return recipients
	end
	local lowerFilterQuery = string.lower(filterQuery)
	return Array.filter(recipients, function(recipient)
		return matchesQuery(
			lowerFilterQuery,
			displayNamesByConversationId[recipient.id] or "",
			descriptionsByConversationId[recipient.id] or ""
		)
	end)
end

local function getDisplayNames(p, recipients, byId, displayName: string)
	local descriptionsByConversationId = {}
	local displayNamesByConversationId = {}
	local isLoading = false
	local loadingConversationIds = {}
	for _, recipient in recipients do
		local id = recipient.id
		local displayName2 = Recipient.getName(recipient, p)
		local entry = byId[id]
		if entry then
			local userInfo, v = readUserInfo(entry.primary, p) -- inferred equivalent call
			local userInfo2, v2 = readUserInfo(entry.second, p) -- inferred equivalent call
			local v3 = v or v2
			if v3 then
				isLoading = true
			end
			local v4 = { displayName = displayName }
			local list = {}
			if userInfo then
				table.insert(list, userInfo)
			else
				table.insert(list, v4)
			end
			if entry.second ~= nil then
				if userInfo2 then
					table.insert(list, userInfo2)
				else
					table.insert(list, v4)
				end
			end
			if displayName2 == "" then
				if v3 then
					loadingConversationIds[id] = true
				else
					displayName2 = formatPeoplePickerUserInfo.formatTitle(list)
				end
			end
			if not v3 then
				descriptionsByConversationId[id] = formatPeoplePickerUserInfo.formatDescription(list)
			end
		end
		displayNamesByConversationId[id] = displayName2
	end
	return {
		descriptionsByConversationId = descriptionsByConversationId,
		displayNamesByConversationId = displayNamesByConversationId,
		isLoading = isLoading,
		loadingConversationIds = loadingConversationIds,
	}
end

local function useConversationDisplayNames(recipients, userId: string, unknownUser: string)
	local result = React.useMemo(function()
		local result = {}
		for _, recipient in recipients do
			local rowUserIds, v = getRowUserIds(recipient, userId) -- inferred equivalent call
			result[recipient.id] = {
				primary = getUserInfoResult(rowUserIds), -- inferred equivalent call
				second = getUserInfoResult(v), -- inferred equivalent call
			}
		end
		return result
	end, { userId, recipients })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return getDisplayNames(p, recipients, result, unknownUser)
		end)
	end, { recipients, unknownUser, result })

	return SignalsReact.useSignalState(computed)
end

local function usePeoplePickerListViewModel(data)
	local userId = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId or 0)
	local localization = useLocalization({ unknownUser = "Feature.Chat.Label.UnknownUser" })
	local conversationDisplayNames = useConversationDisplayNames(data.recipients, userId, localization.unknownUser)
	local displayNamesByConversationId = conversationDisplayNames.displayNamesByConversationId
	local filteredRecipients = React.useMemo(
		function()
			return filterRecipientsByQuery(
				data.recipients,
				data.filterQuery,
				displayNamesByConversationId,
				conversationDisplayNames.descriptionsByConversationId
			)
		end,
		{
			displayNamesByConversationId,
			conversationDisplayNames.descriptionsByConversationId,
			data.filterQuery,
			data.recipients,
		}
	)

	local items = React.useMemo(
		function()
			local result = table.create(#filteredRecipients)
			for k, filteredRecipient in filteredRecipients do
				local id = filteredRecipient.id
				local rowUserIds, secondUserId = getRowUserIds(filteredRecipient, userId) -- inferred equivalent call
				result[k] = {
					description = conversationDisplayNames.descriptionsByConversationId[id],
					displayName = displayNamesByConversationId[id],
					id = id,
					isLoading = conversationDisplayNames.loadingConversationIds[id] == true,
					isSelected = data.selectedConversationIds[id] == true,
					primaryUserId = rowUserIds,
					secondUserId = secondUserId,
				}
			end
			return result
		end,
		{
			conversationDisplayNames.descriptionsByConversationId,
			conversationDisplayNames.loadingConversationIds,
			displayNamesByConversationId,
			userId,
			data.selectedConversationIds,
			filteredRecipients,
		}
	)

	local isLoading = data.isLoading or conversationDisplayNames.isLoading and #items == 0

	return {
		items = items,
		shouldShowEmptyState = #items == 0 and not isLoading,
		skeletonCount = if isLoading then ShareSheetConstants.FIntShareSheetNumAvatarSkeletons else 0,
	}
end

return usePeoplePickerListViewModel