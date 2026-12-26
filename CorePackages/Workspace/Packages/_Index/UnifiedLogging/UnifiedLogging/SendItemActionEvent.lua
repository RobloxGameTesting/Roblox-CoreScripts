local AppStorageService = game:GetService("AppStorageService")
local UnifiedLogging = script:FindFirstAncestor("UnifiedLogging")
local parent = UnifiedLogging.Parent

local Cryo = require(parent.Cryo)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local ContentType = require(UnifiedLogging.ContentType)
local itemActionEvent = require(UnifiedLogging.itemActionEvent)
local userEntryUtils = require(UnifiedLogging.userEntryUtils)
local SduiAnalyticsTypes = require(UnifiedLogging.SduiAnalyticsTypes)
local calculateRowPositionFields = require(UnifiedLogging.calculateRowPositionFields)

local FFlagEnableTopSongsSort = require(parent.SharedFlags).FFlagEnableTopSongsSort

local function fn(
	p,
	p2: number,
	rowNumber: number,
	contentType: string,
	collectionPosition: number,
	collectionId,
	totalNumberOfItems: number,
	actionType: string,
	collectionComponentType: string?,
	itemComponentType: string?,
	positionInRow: number?,
	feedRowNumber: number?
)
	if not p then
		DiscoveryEventErrorLogger.reportError(
			"SendItemActionEventNilEntry",
			`Entry at index {p2} was nil when sending item action event for collection {collectionId}`,
			{
				entryIndex = p2,
				collectionId = collectionId,
			}
		)
		return {}
	end

	return {
		collectionComponentType = collectionComponentType,
		itemComponentType = itemComponentType,
		collectionId = collectionId,
		collectionPosition = collectionPosition,
		totalNumberOfItems = totalNumberOfItems,
		contentType = contentType,
		itemId = p.id,
		itemPosition = p2,
		positionInRow = positionInRow,
		rowNumber = rowNumber,
		feedRowNumber = feedRowNumber,
		positionInTopic = p2,
		actionType = actionType,
	}
end

local function fn2(p, sourceCarousel: string) -- 1 equivalent call inferred from this helper
	local fieldsFromUserEntry = userEntryUtils.extractFieldsFromUserEntry(p)

	return {
		sourceCarousel = sourceCarousel,
		presence = fieldsFromUserEntry.presence,
		friendStatus = fieldsFromUserEntry.friendStatus,
		presenceUniverseId = fieldsFromUserEntry.presenceUniverseId,
	}
end

local function sendFromFriendsCarousel(
	eventIngest,
	appAnalytics,
	p,
	p2: number,
	p3,
	collectionPosition: number,
	sortId,
	totalNumberOfItems: number,
	sourceCarousel: string,
	actionType: string
)
	if not eventIngest or not appAnalytics then
		DiscoveryEventErrorLogger.reportError(
			"SendItemActionEventNilService",
			`Event Ingest or App Analytics was nil when trying to send an itemActionEvent for collection {sortId}`,
			{
				eventIngest = eventIngest,
				appAnalytics = appAnalytics,
				sortId = sortId,
			}
		)
		return
	end

	local user = ContentType.User

	local result = fn(
		p,
		p2,
		1,
		user,
		collectionPosition,
		sortId,
		totalNumberOfItems,
		actionType
	)
	local result2 = fn2(p, sourceCarousel) -- inferred equivalent call

	local union = Cryo.Dictionary.union(result, result2)

	itemActionEvent(eventIngest, p3, user, union)
end

local function sendFromServerDrivenUi(
	eventIngest,
	p,
	p2: number,
	p3,
	p4: string,
	collectionId,
	contentType: string,
	p5: number,
	collectionPosition: number,
	totalNumberOfItems: number,
	_: number?,
	actionType: string,
	options,
	p6: number?
)
	if not eventIngest then
		DiscoveryEventErrorLogger.reportError(
			"SendItemActionEventFromSduiNilService",
			`Event Ingest was nil when trying to send an itemActionEvent for collection {collectionId}`,
			{
				eventIngest = eventIngest,
				collectionId = collectionId,
			}
		)
		return
	end

	local rowPositionFields = calculateRowPositionFields(p2, p5, p6)

	local result = fn(
		p,
		p2,
		rowPositionFields.rowInSort,
		contentType,
		collectionPosition,
		collectionId,
		totalNumberOfItems,
		actionType,
		p3.collectionComponentType,
		p.itemComponentType,
		rowPositionFields.positionInRow,
		rowPositionFields.rowOnPage
	)

	local joined = Cryo.Dictionary.join(p3, p, options or {}, result)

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

	itemActionEvent(eventIngest, p4, contentType, joined)
end

local function fn3(
	eventIngest,
	appAnalytics,
	p,
	rowNumber: number,
	p2: number,
	p3,
	collectionPosition: number,
	collectionId: string,
	totalNumberOfItems: number,
	contentType: string,
	actionType: string
)
	if not eventIngest or not appAnalytics then
		DiscoveryEventErrorLogger.reportError(
			"SendItemActionEventNilServiceItemCollection",
			"Event Ingest or App Analytics was nil when trying to send an itemActionEvent for collection",
			{
				eventIngest = eventIngest,
				appAnalytics = appAnalytics,
			}
		)
		return
	end

	local result = fn(
		p,
		p2,
		rowNumber,
		contentType,
		collectionPosition,
		collectionId,
		totalNumberOfItems,
		actionType
	)

	itemActionEvent(eventIngest, p3, contentType, result)
end

return {
	sendFromItemCollection = if FFlagEnableTopSongsSort then fn3 else nil,
	sendFromFriendsCarousel = sendFromFriendsCarousel,
	sendFromServerDrivenUi = sendFromServerDrivenUi,
}