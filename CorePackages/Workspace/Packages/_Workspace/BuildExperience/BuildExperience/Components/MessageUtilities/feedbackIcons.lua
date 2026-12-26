local HttpService = game:GetService("HttpService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Promise = require(parent.Promise)

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local PlaceVersionHistory = require(parent.DataHydration.PlaceVersionHistory)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local FeedbackAction = require(script.Parent.FeedbackAction)
local UserFeedback = require(script.Parent.UserFeedback)
local GetAgentRollbackRequestStore = require(BuildExperience.Stores.GetAgentRollbackRequestStore)

local IconName = Foundation.Enums.IconName
local Debug = CreatorAgentChat.debug
local defineFastInt = game:DefineFastInt("BuildAgentRollbackNoteTimeoutSeconds", 5)

local function getRollbackTargetVersionNumber(value) -- 2 equivalent calls inferred from this helper
	if value.rollbackTargetVersionNumber ~= nil then
		return value.rollbackTargetVersionNumber
	end

	local publishedVersionNumber = value.publishedVersionNumber
	if publishedVersionNumber ~= nil and publishedVersionNumber > 1 then
		return publishedVersionNumber - 1
	end

	return nil
end

local function canRevert(p): boolean
	return p.placeId ~= nil and getRollbackTargetVersionNumber(p) ~= nil -- inferred equivalent call
end
local function getFeedbackIcons(data)
	local feedbackIcons = {}
	if data ~= nil and data.includeCopy then
		table.insert(feedbackIcons, {
			iconName = data.copyIconName or IconName.TwoStackedSquares,
			action = FeedbackAction.COPY,
			testId = data.copyTestId,
		})
	end
	local isRatingDisabled = if data ~= nil then data.isRatingDisabled else nil
	table.insert(feedbackIcons, {
		iconName = IconName.ThumbUp,
		action = FeedbackAction.THUMBS_UP,
		isDisabled = isRatingDisabled,
	})

	table.insert(feedbackIcons, {
		iconName = IconName.ThumbDown,
		action = FeedbackAction.THUMBS_DOWN,
		isDisabled = isRatingDisabled,
	})

	if data ~= nil and data.includeRevert then
		table.insert(feedbackIcons, {
			iconName = IconName.ArrowCurlToLeft,
			action = FeedbackAction.REVERT,
			isDisabled = data.isRevertDisabled,
			allowRepeatedActivation = true,
		})
	end
	return feedbackIcons
end

local function formatDebugValue(rawError) -- 3 equivalent calls inferred from this helper
	if typeof(rawError) == "table" then
		local success, result = pcall(function()
			return HttpService:JSONEncode(rawError)
		end)
		if success then
			return result
		end
	end
	return tostring(rawError)
end

local function getVersionNumber(placeVersion): number? -- 1 equivalent call inferred from this helper
	return tonumber(placeVersion.version)
end

local function findVersionNote(p, rollbackTargetVersionNumber: number)
	if p == nil or typeof(p.placeVersions) ~= "table" then
		return nil
	end

	for _, placeVersion in p.placeVersions do
		if getVersionNumber(placeVersion) == rollbackTargetVersionNumber then -- inferred equivalent call
			return {
				title = placeVersion.title,
				description = placeVersion.description,
			}
		end
	end

	return nil
end

local function fetchVersionNote(
	placeVersionHistoryStore,
	placeId: number,
	rollbackTargetVersionNumber: number,
	cursor: string?,
	depth: number
) -- 1 equivalent call inferred from this helper
	if depth <= 0 then
		return Promise.resolve(nil)
	end
	return placeVersionHistoryStore.fetchPageHistory(placeId, { cursor = cursor }):andThen(function(p)
		local versionNote = findVersionNote(p, rollbackTargetVersionNumber)
		if versionNote ~= nil then
			return versionNote
		elseif p.nextCursor ~= nil and p.nextCursor ~= "" then
			return fetchVersionNote(
				placeVersionHistoryStore,
				placeId,
				rollbackTargetVersionNumber,
				p.nextCursor,
				depth - 1
			)
		end

		return nil
	end)
end

local function requestAgentRollback(feedbackIds)
	local placeId = feedbackIds.placeId
	local rollbackTargetVersionNumber = getRollbackTargetVersionNumber(feedbackIds) -- inferred equivalent call
	if placeId == nil or rollbackTargetVersionNumber == nil then
		Debug.log("warn", "agent feedback revert missing rollback ids", {
			feedbackIds = feedbackIds,
		})
		return Promise.reject("agent_rollback_missing_ids")
	end

	local agentRollbackRequestStore = GetAgentRollbackRequestStore(false)
	local v, v2 = agentRollbackRequestStore.beginRequest({
		universeId = feedbackIds.universeId,
		placeId = placeId,
	})
	if v ~= nil then
		local placeVersionHistoryStore = PlaceVersionHistory.getPlaceVersionHistoryStore()

		fetchVersionNote(placeVersionHistoryStore, placeId, rollbackTargetVersionNumber, nil, 3):timeout(defineFastInt) -- inferred equivalent call
			:catch(function(rawError)
				Debug.log("warn", "agent feedback revert source note load failed", {
					placeId = placeId,
					restoredVersion = rollbackTargetVersionNumber,
					error = formatDebugValue(rawError), -- inferred equivalent call
					rawError = rawError,
				})
				return nil
			end)
			:andThen(function(p)
				agentRollbackRequestStore.setRequestData(v, {
					versionNumber = rollbackTargetVersionNumber,
					noteTitle = if p ~= nil then p.title else nil,
					noteDescription = if p ~= nil then p.description else nil,
				})
			end)
			:catch(function(rawError)
				Debug.log("warn", "agent feedback revert request preparation failed", {
					placeId = placeId,
					restoredVersion = rollbackTargetVersionNumber,
					error = formatDebugValue(rawError), -- inferred equivalent call
					rawError = rawError,
				})
				agentRollbackRequestStore.failRequest(v)
			end)
	end
	return v2:catch(function(rawError)
		Debug.log("warn", "agent feedback revert request failed", {
			placeId = placeId,
			versionToRollback = rollbackTargetVersionNumber,
			error = formatDebugValue(rawError), -- inferred equivalent call
			rawError = rawError,
		})
		error(rawError)
	end)
end

return {
	canRevert = canRevert,
	getRollbackTargetVersionNumber = getRollbackTargetVersionNumber,
	getFeedbackIcons = getFeedbackIcons,
	requestAgentRollback = requestAgentRollback,
}