local AppStorageService = game:GetService("AppStorageService")
local UnifiedLogging = script:FindFirstAncestor("UnifiedLogging")
local parent = UnifiedLogging.Parent

local ArgCheck = require(parent.ArgCheck)
local Cryo = require(parent.Cryo)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local ContentType = require(UnifiedLogging.ContentType)
local itemImpressionsEvent = require(UnifiedLogging.itemImpressionsEvent)
local sduiCustomImpressionsEvent = require(UnifiedLogging.sduiCustomImpressionsEvent)
local userEntryUtils = require(UnifiedLogging.userEntryUtils)
local buildItemMetadataFields = require(UnifiedLogging.buildItemMetadataFields)
local buildGameMetadataFields = require(UnifiedLogging.buildGameMetadataFields)
local SduiAnalyticsTypes = require(UnifiedLogging.SduiAnalyticsTypes)

local FFlagLuaAppDesktopFriendCarouselClicks = require(parent.SharedFlags).FFlagLuaAppDesktopFriendCarouselClicks
local FFlagProfilePlatformEnableImpressions = require(parent.SharedFlags).FFlagProfilePlatformEnableImpressions
local FFlagItemImpressionsAddGameMetadata = require(parent.SharedFlags).FFlagItemImpressionsAddGameMetadata
local FFlagEnableTopSongsSort = require(parent.SharedFlags).FFlagEnableTopSongsSort

local function fn(
	entryIndexes,
	list,
	contentType: string,
	p: number,
	collectionPosition: number,
	collectionId,
	p2: number?,
	collectionComponentType: string?,
	p3: string?,
	p4: number?
)
	local list2 = {}
	local entryIndexes2 = {}
	local list3 = {}
	local entryIndexes3 = {}
	local list4 = {}
	local list5 = {}

	for _, entryIndex in entryIndexes do
		local item = list and list[entryIndex] or nil

		if item ~= nil then
			table.insert(list2, item.id)
			table.insert(entryIndexes2, entryIndex)
			table.insert(entryIndexes3, entryIndex)
			local v, v2

			if p and p > 0 then
				v = math.ceil(entryIndex / p)
				v2 = entryIndex % p

				if v2 == 0 then
					v2 = p
				end

				table.insert(list3, v)
			else
				ArgCheck.assert(p ~= 0)

				v = 1
				v2 = entryIndex
			end

			if p4 then
				local v3 = p4 + v - 1
				table.insert(list4, v3)
				table.insert(list5, v2)
			end
		else
			DiscoveryEventErrorLogger.reportError(
				"SendItemImpressionsEventNilEntry",
				`Entry at index {entryIndex} was nil when sending item impressions for collection {collectionId}`,
				{
					entryIndex = entryIndex,
					collectionId = collectionId,
				}
			)
		end
	end

	local len = #list2
	ArgCheck.assert(len == #entryIndexes2)
	if #list3 > 0 then
		ArgCheck.assert(len == #list3)
	end
	if #list4 > 0 then
		ArgCheck.assert(len == #list4)
	end
	if #list5 > 0 then
		ArgCheck.assert(len == #list5)
	end

	local state = {
		contentType = contentType,
		itemIds = table.concat(list2, ","),
		itemPositions = table.concat(entryIndexes2, ","),
		positionsInTopic = table.concat(entryIndexes3, ","),
		collectionPosition = collectionPosition,
		collectionId = collectionId,
		totalNumberOfItems = if p2 then p2 elseif list then #list else 0,
		collectionComponentType = collectionComponentType,
		collectionIdStr = if FFlagProfilePlatformEnableImpressions then p3 else nil,
	}

	if #list3 > 0 then
		state.rowNumbers = table.concat(list3, ",")
	end
	if #list4 > 0 then
		state.feedRowNumbers = table.concat(list4, ",")
	end
	if #list5 > 0 then
		state.positionsInRow = table.concat(list5, ",")
	end

	return state
end

local function fn2(items, list, sourceCarousel: string)
	local list2 = {}
	local list3 = {}
	local universeIds = {}

	for _, item in items do
		local item2 = list and list[item] or nil

		if item2 ~= nil then
			if FFlagLuaAppDesktopFriendCarouselClicks then
				local fieldsFromUserEntry = userEntryUtils.extractFieldsFromUserEntry(item2)

				table.insert(list2, fieldsFromUserEntry.presence)
				table.insert(list3, fieldsFromUserEntry.friendStatus)
				table.insert(universeIds, fieldsFromUserEntry.presenceUniverseId)
			else
				table.insert(list2, item2.presence and item2.presence.userPresenceType or "")

				local text = item2.isFriend and "friend" or "notFriend"
				table.insert(list3, text)

				table.insert(
					universeIds,
					if item2.presence and item2.presence.universeId and item2.presence.universeId ~= "" then item2.presence.universeId else "-1"
				)
			end
		end
	end

	return {
		sourceCarousel = sourceCarousel,
		presences = table.concat(list2, ","),
		friendStatuses = table.concat(list3, ","),
		presenceUniverseIds = table.concat(universeIds, ","),
	}
end

local function sendFromFriendsCarousel(
	eventIngest,
	appAnalytics,
	list,
	list2,
	p,
	collectionPosition: number,
	sortId,
	sourceCarousel: string
)
	if not eventIngest or not appAnalytics then
		if FFlagLuaAppDesktopFriendCarouselClicks then
			DiscoveryEventErrorLogger.reportError(
				"SendItemImpressionsService",
				`Event Ingest or App Analytics was nil when trying to send itemImpressions for collection {sortId}`,
				{
					eventIngest = eventIngest,
					appAnalytics = appAnalytics,
					sortId = sortId,
				}
			)
		end
		return
	end

	if not list or #list == 0 then
		return
	end

	if not list2 or #list2 == 0 then
		return
	end

	local len = #list2
	local user = ContentType.User

	local state = fn(list, list2, user, len, collectionPosition, sortId)

	local result = fn2(list, list2, sourceCarousel)

	local union = Cryo.Dictionary.union(state, result)

	itemImpressionsEvent(eventIngest, p, user, union)
end

local fn3 = if FFlagProfilePlatformEnableImpressions
	then function(
		eventIngest,
		appAnalytics,
		list,
		list2,
		p: number,
		p2: string,
		contentType: string,
		collectionPosition: number,
		collectionIdStr: string
	)
		if not eventIngest or not appAnalytics then
			DiscoveryEventErrorLogger.reportError(
				"SendItemImpressionsFromProfile",
				`Event Ingest or App Analytics was nil when trying to send itemImpressions for collection {collectionIdStr} on Profile Platform`,
				{
					eventIngest = eventIngest,
					appAnalytics = appAnalytics,
					collectionIdStr = collectionIdStr,
				}
			)
			return
		end

		if not list or #list == 0 then
			return
		end

		if not list2 or #list2 == 0 then
			return
		end

		local state = fn(
			list,
			list2,
			contentType,
			p,
			collectionPosition,
			nil,
			#list2,
			nil,
			collectionIdStr
		)

		if FFlagItemImpressionsAddGameMetadata then
			local currentState = state

			if contentType == ContentType.Game then
				local gameMetadataFields = buildGameMetadataFields(list, list2, collectionIdStr)
				currentState = Cryo.Dictionary.union(currentState, gameMetadataFields)
			end

			itemImpressionsEvent(eventIngest, p2, contentType, currentState)
		else
			itemImpressionsEvent(eventIngest, p2, contentType, state)
		end
	end
	else nil

local function sendFromServerDrivenUi(
	player,
	list,
	list2,
	p,
	p2: string,
	collectionId,
	contentType: string,
	p3: number,
	collectionPosition: number,
	p4: number?,
	p5: string?
)
	if not player then
		DiscoveryEventErrorLogger.reportError(
			"SendItemImpressionsFromSduiNilService",
			`Event Ingest was nil when trying to send itemImpressions for collection {collectionId}`,
			{ collectionId = collectionId }
		)
		return
	end

	if not list or #list == 0 then
		return
	end

	if not list2 or #list2 == 0 then
		return
	end
	if not p then
		return
	end
	local state = fn(
		list,
		list2,
		contentType,
		p3,
		collectionPosition,
		collectionId,
		p.totalNumberOfItems,
		p.collectionComponentType,
		nil,
		p4
	)

	local itemMetadataFields = buildItemMetadataFields(list, list2, collectionId)

	local joined = Cryo.Dictionary.join(p, itemMetadataFields, state)

	local mobileAdvertisingId = AppStorageService:GetItem("MobileAdvertisingId")
	if mobileAdvertisingId and mobileAdvertisingId ~= "" then
		joined.mobileAdvertisingId = mobileAdvertisingId
	end

	if
		joined.collectionId
		and type(joined.collectionId) == "string"
		and type(tonumber(joined.collectionId)) ~= "number"
	then
		joined.collectionIdStr = joined.collectionId
		joined.collectionId = nil
	end

	if p5 then
		sduiCustomImpressionsEvent(p5, p2, joined)
	else
		itemImpressionsEvent(player, p2, contentType, joined)
	end
end

local function fn4(
	eventIngest,
	appAnalytics,
	list,
	list2,
	p: number,
	p2,
	collectionPosition: number,
	contentType: string,
	p3: number,
	sortId: number?,
	p4: string?
)
	if not eventIngest or not appAnalytics then
		DiscoveryEventErrorLogger.reportError(
			"SendItemImpressionsService",
			`Event Ingest or App Analytics was nil when trying to send itemImpressions for collection {sortId}`,
			{
				eventIngest = eventIngest,
				appAnalytics = appAnalytics,
				sortId = sortId,
			}
		)
		return
	end

	if not list or #list == 0 then
		return
	end

	if not list2 or #list2 == 0 then
		return
	end

	local result = fn(
		list,
		list2,
		contentType,
		p,
		collectionPosition,
		sortId,
		p3,
		nil,
		p4
	)
	if FFlagItemImpressionsAddGameMetadata then
		if contentType == ContentType.Game then
			local gameMetadataFields = buildGameMetadataFields(list, list2, p4)
			result = Cryo.Dictionary.union(result, gameMetadataFields)
		end
	end

	itemImpressionsEvent(eventIngest, p2, contentType, result)
end

return {
	sendFromFriendsCarousel = sendFromFriendsCarousel,
	sendFromItemCollection = if FFlagEnableTopSongsSort then fn4 else nil,
	sendFromProfile = if FFlagProfilePlatformEnableImpressions then fn3 else nil,
	sendFromServerDrivenUi = sendFromServerDrivenUi,
}