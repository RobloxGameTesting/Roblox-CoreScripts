local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local chatTypes = require(script.Parent.chatTypes)
local FFlagBuildAdUpsell = require(BuildExperience.Flags.FFlagBuildAdUpsell)
local FFlagBuildExperienceOpenTurnResume = require(BuildExperience.Flags.FFlagBuildExperienceOpenTurnResume)
local FFlagBuildExperienceResumeAfterStop = require(BuildExperience.Flags.FFlagBuildExperienceResumeAfterStop)

local FFlagBuildExperienceUserMessageMergeGuard = require(BuildExperience.Flags.FFlagBuildExperienceUserMessageMergeGuard)
local FFlagBuildChatKeepSentImagePreviews = require(BuildExperience.Flags.FFlagBuildChatKeepSentImagePreviews)
local FFlagBuildExperienceThoughtStatus = CreatorAgentChat.FFlagBuildExperienceThoughtStatus
local FFlagBuildExperienceGameListLiveHeader = CreatorAgentChat.FFlagBuildExperienceGameListLiveHeader

local PublishToolUtils = CreatorAgentChat.PublishToolUtils
local TurnStateReducer = CreatorAgentChat.TurnStateReducer
local SubagentTasks = CreatorAgentChat.SubagentTasks

local function getEmittedAtSeconds(item)
	local meta = item._meta
	local roblox = if typeof(meta) == "table" then meta._roblox else nil
	local emittedTime = if typeof(roblox) == "table" then roblox.emittedTime else nil
	if typeof(emittedTime) ~= "string" then
		return nil
	end
	local success, result = pcall(DateTime.fromIsoDate, emittedTime)
	if not success or result == nil then
		return nil
	end
	return result.UnixTimestamp
end

local function contentBlockToText(p) -- 2 equivalent calls inferred from this helper
	if p ~= nil and p.type == "text" and typeof(p.text) == "string" then
		return p.text
	end
	return ""
end

local function contentBlockToImage(p) -- 2 equivalent calls inferred from this helper
	if p ~= nil and p.type == "image" and typeof(p.uri) == "string" and p.uri ~= "" then
		return { uri = p.uri }
	end
	return nil
end

local function contentBlockToResourceAttachment(data)
	if
		data ~= nil
		and data.type == "resource_link"
		and typeof(data.name) == "string"
		and data.name ~= ""
		and typeof(data.uri) == "string"
		and data.uri ~= ""
	then
		return {
			type = "resource_link",
			name = data.name,
			uri = data.uri,
			mimeType = if typeof(data.mimeType) == "string" then data.mimeType else nil,
		}
	end

	if
		data ~= nil
		and data.type == "resource"
		and typeof(data.resource) == "table"
		and typeof(data.resource.uri) == "string"
		and data.resource.uri ~= ""
		and typeof(data.resource.text) == "string"
	then
		return {
			type = "resource",
			resource = data.resource,
		}
	end
	return nil
end

local function contentBlocksToText(content): string
	if typeof(content) ~= "table" then
		return ""
	end
	local list = {}
	for _, item in content do
		local result = contentBlockToText(item) -- inferred equivalent call
		if result ~= "" then
			table.insert(list, result)
		end
	end
	return table.concat(list)
end

local function contentBlocksToImages(content)
	local result = {}
	if typeof(content) ~= "table" then
		return result
	end
	for _, item in content do
		local result2 = contentBlockToImage(item) -- inferred equivalent call
		if result2 ~= nil then
			table.insert(result, result2)
		end
	end
	return result
end

local function contentBlocksToResourceAttachments(content)
	local result = {}
	if typeof(content) ~= "table" then
		return result
	end
	for _, item in content do
		local result2 = contentBlockToResourceAttachment(item)
		if result2 ~= nil then
			table.insert(result, result2)
		end
	end
	return result
end

local function getSequenceId(p) -- 5 equivalent calls inferred from this helper
	local sequenceId = p.sequenceId
	return if typeof(sequenceId) == "number" and sequenceId >= 0 then sequenceId else nil
end

local function asOptimisticallyCancelled(turnState) -- 1 equivalent call inferred from this helper
	return TurnStateReducer.applySessionUpdate(
		turnState,
		{ sessionUpdate = "state_change", state = "idle", stop_reason = "cancelled" },
		nil
	)
end

local function getMessageId(item) -- 1 equivalent call inferred from this helper
	local messageId = item.messageId
	return if typeof(messageId) == "string" and messageId ~= "" then messageId else nil
end

local function isAssistantTurnUpdate(sessionUpdate) -- 1 equivalent call inferred from this helper
	return sessionUpdate == "agent_message"
		or sessionUpdate == "agent_message_chunk"
		or sessionUpdate == "tool_call_update"
		or sessionUpdate == "tool_call_content_chunk"
		or sessionUpdate == "state_change"
		or FFlagBuildExperienceThoughtStatus and sessionUpdate == "agent_thought_chunk"
end

local function hasAssistantTurnContent(emptyTurnState): boolean -- 2 equivalent calls inferred from this helper
	return emptyTurnState.assistantText ~= "" or #emptyTurnState.activityItems > 0 or emptyTurnState.toolCallCount > 0
end

local function hasContentBeyondThoughts(emptyTurnState): boolean -- 1 equivalent call inferred from this helper
	if emptyTurnState.assistantText ~= "" or emptyTurnState.toolCallCount > 0 then
		return true
	end
	for _, activityItem in emptyTurnState.activityItems do
		if activityItem.kind ~= "thought" then
			return true
		end
	end
	return false
end

local function shouldEmitAssistantTurn(emptyTurnState, flag: boolean?)
	return (if FFlagBuildExperienceThoughtStatus then hasContentBeyondThoughts(emptyTurnState) else hasAssistantTurnContent(emptyTurnState)) -- inferred equivalent call
		or #emptyTurnState.pendingAgentMessageContent > 0
		or FFlagBuildExperienceThoughtStatus
			and flag
			and emptyTurnState.latestThought ~= nil
			and not emptyTurnState.isDone
		or emptyTurnState.status == "cancelled"
		or emptyTurnState.stopReason == "cancelled"
		or emptyTurnState.stopReason == "error"
end

local function orderedBySequenceId(items) -- 1 equivalent call inferred from this helper
	local clone = table.clone(items)
	table.sort(clone, function(a, b)
		return (getSequenceId(a) or -1) < (getSequenceId(b) or -1) -- inferred equivalent call
	end)

	return clone
end

local function parseChatItems(items, sessionId: string, startsMidTurn: boolean)
	local list = {}

	local startSequenceIds = {}
	local emptyTurnState
	local startSequenceId
	local endSequenceId
	local sequenceIds = {}
	local flag = false

	local v = FFlagBuildExperienceGameListLiveHeader and startsMidTurn

	local function flushActiveTurn(flag2: boolean?)
		if emptyTurnState ~= nil and flag and shouldEmitAssistantTurn(
			emptyTurnState,
			if FFlagBuildExperienceThoughtStatus then flag2 else nil
		) then
			table.insert(list, {
				kind = "assistant_turn",
				startSequenceId = startSequenceId,
				endSequenceId = endSequenceId,
				sequenceIds = sequenceIds,
				turnState = emptyTurnState,
			})
		elseif
			FFlagBuildExperienceResumeAfterStop
			and emptyTurnState ~= nil
			and flag
			and startSequenceId ~= nil
			and emptyTurnState.isDone
		then
			table.insert(startSequenceIds, startSequenceId)
		end
		emptyTurnState = nil
		startSequenceId = nil
		endSequenceId = nil
		sequenceIds = {}
		flag = false
	end

	local function appendUserMessage(messageId: string?, sequenceId: number?, text: string, images, resourceAttachments)
		if text == "" and #images == 0 and #resourceAttachments == 0 then
			return
		end
		local item = list[#list]
		if
			item ~= nil
			and item.kind == "user_message"
			and item.messageId == messageId
			and (not FFlagBuildExperienceUserMessageMergeGuard or messageId ~= nil)
		then
			item.text ..= text
			for _, image in images do
				table.insert(item.images, image)
			end
			for _, resourceAttachment in resourceAttachments do
				table.insert(item.resourceAttachments, resourceAttachment)
			end
			return
		end
		local v = {
			kind = "user_message",
			messageId = messageId,
			sequenceId = sequenceId,
			text = text,
			images = images,
			resourceAttachments = resourceAttachments,
		}
		table.insert(list, v)
	end

	local function markLatestTurnPast() -- 2 equivalent calls inferred from this helper
		for i = #list, 1, -1 do
			local item = list[i]
			if item.kind == "assistant_turn" then
				item.isPast = true
				return
			end
		end
	end

	for _, item in items do
		local sessionUpdate = item.sessionUpdate
		local sequenceId = getSequenceId(item) -- inferred equivalent call
		if sessionUpdate == "user_message" or sessionUpdate == "user_message_chunk" then
			if emptyTurnState ~= nil and hasAssistantTurnContent(emptyTurnState) then -- inferred equivalent call
				flushActiveTurn()
			end
			local text
			if sessionUpdate == "user_message" then
				text = contentBlocksToText(item.content)
			else
				text = contentBlockToText(item.content) -- inferred equivalent call
			end
			local list2

			if sessionUpdate == "user_message" then
				list2 = contentBlocksToImages(item.content)
			else
				list2 = {}
				local result = contentBlockToImage(item.content) -- inferred equivalent call
				if result ~= nil then
					table.insert(list2, result)
				end
			end
			local list3

			if sessionUpdate == "user_message" then
				list3 = contentBlocksToResourceAttachments(item.content)
			else
				list3 = {}
				local result = contentBlockToResourceAttachment(item.content)
				if result ~= nil then
					table.insert(list3, result)
				end
			end
			appendUserMessage(getMessageId(item), sequenceId, text, list2, list3) -- inferred equivalent call

			if FFlagBuildExperienceGameListLiveHeader then
				v = false
				if startsMidTurn then
					markLatestTurnPast() -- inferred equivalent call
				end
			end
		elseif isAssistantTurnUpdate(sessionUpdate) then -- inferred equivalent call
			if emptyTurnState == nil then
				emptyTurnState = TurnStateReducer.createEmptyTurnState(sessionId)

				if FFlagBuildExperienceGameListLiveHeader and startsMidTurn then
					markLatestTurnPast() -- inferred equivalent call
				end

				if FFlagBuildExperienceGameListLiveHeader and v then
					flag = true
					v = false
				end
			end
			if sessionUpdate == "state_change" and item.state == "running" then
				flag = true
			end
			if sequenceId ~= nil then
				table.insert(sequenceIds, sequenceId)
				if startSequenceId == nil or sequenceId < startSequenceId then
					startSequenceId = sequenceId
				end
				if endSequenceId == nil or sequenceId > endSequenceId then
					endSequenceId = sequenceId
				end
			end
			emptyTurnState = TurnStateReducer.applySessionUpdate(emptyTurnState, item, {
				sequenceNumber = sequenceId,
			})
			if emptyTurnState.isDone then
				flushActiveTurn()
			end
		end
	end

	local v2

	if
		FFlagBuildExperienceOpenTurnResume
		and emptyTurnState ~= nil
		and flag
		and not emptyTurnState.isDone
		and not shouldEmitAssistantTurn(
			emptyTurnState,
			if FFlagBuildExperienceThoughtStatus then true else nil
		)
	then
		local clone = table.clone(sequenceIds)
		local lastEmittedAtSeconds
		for _, item in items do
			local sequenceId = getSequenceId(item) -- inferred equivalent call
			if sequenceId ~= nil and sequenceId >= (startSequenceId or 0) then
				if not table.find(clone, sequenceId) then
					table.insert(clone, sequenceId)
				end
				local emittedAtSeconds = getEmittedAtSeconds(item)
				if
					emittedAtSeconds ~= nil
					and (lastEmittedAtSeconds == nil or emittedAtSeconds > lastEmittedAtSeconds)
				then
					lastEmittedAtSeconds = emittedAtSeconds
				end
			end
		end
		table.sort(clone)
		v2 = {
			turnState = emptyTurnState,
			startSequenceId = startSequenceId,
			sequenceIds = clone,
			lastEmittedAtSeconds = lastEmittedAtSeconds,
		}
	end

	flushActiveTurn(if FFlagBuildExperienceThoughtStatus then true else nil)
	return list, v2, startSequenceIds
end

local function buildUserMessageItem(chatItem, sessionId: string?)
	local id
	if sessionId ~= nil and chatItem.sequenceId ~= nil then
		id = `{sessionId}:{chatItem.sequenceId}:user`
	else
		id = chatItem.messageId
	end
	return {
		kind = "user_message",
		id = id,
		text = chatItem.text,
		images = chatItem.images,
		resourceAttachments = if #chatItem.resourceAttachments > 0 then chatItem.resourceAttachments else nil,
	}
end

local function withSentImages(images, sentImagesByUri)
	local images2 = table.create(#images)
	for _, image in images do
		local sentImage = if image.uri ~= nil then sentImagesByUri[image.uri] else nil
		table.insert(images2, if sentImage ~= nil then sentImage else image)
	end
	return images2
end

local function getEventMeta(turnState, sequenceId: number?) -- 2 equivalent calls inferred from this helper
	if sequenceId == nil or turnState.eventMetaBySequenceId == nil then
		return nil
	end
	return turnState.eventMetaBySequenceId[sequenceId]
end

local function resolveTurnId(turnState, chatItem)
	local eventMeta = getEventMeta(turnState, chatItem.endSequenceId) -- inferred equivalent call
	if eventMeta ~= nil and eventMeta.turnId ~= nil then
		return eventMeta.turnId
	end
	for _, sequenceId in chatItem.sequenceIds do
		local eventMeta2 = getEventMeta(turnState, sequenceId) -- inferred equivalent call
		if eventMeta2 ~= nil and eventMeta2.turnId ~= nil then
			return eventMeta2.turnId
		end
	end
	return nil
end

local function buildTurnFeedbackIds(chatItem, data)
	local latestSuccessfulResult = PublishToolUtils.getLatestSuccessfulResult(chatItem.turnState)
	return {
		universeId = data.universeId,
		placeId = data.placeId,
		sessionId = data.sessionId,
		sequenceId = chatItem.endSequenceId,
		turnId = resolveTurnId(chatItem.turnState, chatItem),
		publishedVersionNumber =
			if latestSuccessfulResult ~= nil then latestSuccessfulResult.publishedVersionNumber else nil,
		rollbackTargetVersionNumber =
			if latestSuccessfulResult ~= nil then latestSuccessfulResult.rollbackTargetVersionNumber else nil,
	}
end

local function parseSessionStream(items, data)
	local sessionId = data.sessionId
	local chatItems, v, startSequenceIds = parseChatItems(
		orderedBySequenceId(items), -- inferred equivalent call
		sessionId or "",
		FFlagBuildExperienceGameListLiveHeader and data.startsMidTurn == true
	)

	local latestSequenceId
	for _, item in items do
		local sequenceId = getSequenceId(item) -- inferred equivalent call
		if sequenceId ~= nil and (latestSequenceId == nil or sequenceId > latestSequenceId) then
			latestSequenceId = sequenceId
		end
	end

	local messages = {}
	local includesPublishTool = false
	local subagentTaskState
	local activeTurnItemIndex
	local activeTurnState
	local startSequenceId
	local sequenceIds
	local len
	local cancelledTurnEnded = false
	local latestDoneTurnStartSequenceId

	for _, startSequenceId2 in startSequenceIds do
		if latestDoneTurnStartSequenceId == nil or startSequenceId2 > latestDoneTurnStartSequenceId then
			latestDoneTurnStartSequenceId = startSequenceId2
		end
		if startSequenceId2 == data.optimisticCancelledStartSequenceId then
			cancelledTurnEnded = true
		end
	end

	for _, chatItem in chatItems do
		if chatItem.kind == "user_message" then
			table.insert(messages, buildUserMessageItem(chatItem, sessionId))
			if FFlagBuildChatKeepSentImagePreviews and data.sentImagesByUri ~= nil then
				local message = messages[#messages]
				message.images = withSentImages(message.images, data.sentImagesByUri)
			end
		else
			local turnState = chatItem.turnState
			if FFlagBuildExperienceResumeAfterStop and turnState.isDone and chatItem.startSequenceId ~= nil then
				local chatItemStartSequenceId = chatItem.startSequenceId
				if latestDoneTurnStartSequenceId == nil or chatItemStartSequenceId > latestDoneTurnStartSequenceId then
					latestDoneTurnStartSequenceId = chatItemStartSequenceId
				end
				if chatItemStartSequenceId == data.optimisticCancelledStartSequenceId then
					cancelledTurnEnded = true
				end
			end
			local flag = data.optimisticCancelledStartSequenceId ~= nil
				and chatItem.startSequenceId == data.optimisticCancelledStartSequenceId
				and not turnState.isDone
			if flag then
				turnState = asOptimisticallyCancelled(turnState) -- inferred equivalent call
			end
			local includesPublishPlaceTool = PublishToolUtils.includesPublishPlaceTool(turnState)
			if includesPublishPlaceTool then
				includesPublishTool = true
			end
			local subagentTasks = SubagentTasks.fromTurnState(turnState)
			if subagentTasks ~= nil then
				subagentTaskState = subagentTasks
			end

			local text
			if sessionId ~= nil and chatItem.startSequenceId ~= nil then
				text = `{sessionId}:{chatItem.startSequenceId}`
			end

			local flag2 = not turnState.isDone
			table.insert(messages, {
				kind = "assistant_turn",
				id = text,
				isDone = turnState.isDone,
				turnState = turnState,
				turnKey = text,
				startSequenceId = chatItem.startSequenceId,
				endSequenceId = chatItem.endSequenceId,
				isOptimisticallyCancelled = if FFlagBuildAdUpsell and flag then true else nil,

				optimisticLocalTools = if flag2 then data.optimisticLocalTools else nil,
				universeId = data.universeId,
				sessionId = sessionId,
				turnFeedbackIds = buildTurnFeedbackIds(chatItem, data),
			})

			if includesPublishPlaceTool and turnState.isDone then
				len = #messages
			end

			if flag2 and (not FFlagBuildExperienceGameListLiveHeader or chatItem.isPast ~= true) then
				activeTurnItemIndex = #messages
				activeTurnState = turnState
				startSequenceId = chatItem.startSequenceId
				sequenceIds = chatItem.sequenceIds
			end
		end
	end

	local hasOpenTurn = false
	local turnState
	local startSequenceId2
	local sequenceIds2

	local flag = v ~= nil
		and v.lastEmittedAtSeconds ~= nil
		and (data.nowUnixSeconds or os.time()) - v.lastEmittedAtSeconds > 600
	if
		v ~= nil
		and not flag
		and (
			data.optimisticCancelledStartSequenceId == nil
			or v.startSequenceId ~= data.optimisticCancelledStartSequenceId
		)
	then
		turnState = v.turnState
		startSequenceId2 = v.startSequenceId
		sequenceIds2 = v.sequenceIds
	end
	if FFlagBuildExperienceOpenTurnResume then
		hasOpenTurn = activeTurnItemIndex ~= nil or turnState ~= nil
	end

	if len ~= nil then
		messages[len].isLatestPublishTurn = true
	end

	local isAwaitingUserMessageEcho = false
	local pendingUserMessage = data.pendingUserMessage
	local pendingUserImages = data.pendingUserImages or {}
	local pendingUserResourceAttachments = data.pendingUserResourceAttachments or {}
	if
		pendingUserMessage ~= nil and pendingUserMessage ~= ""
		or #pendingUserImages > 0
		or #pendingUserResourceAttachments > 0
	then
		local pendingUserMessageAfterSequenceId = data.pendingUserMessageAfterSequenceId or -1
		local found = false
		for _, chatItem in chatItems do
			if chatItem.kind == "user_message" then
				local sequenceId = chatItem.sequenceId
				if sequenceId ~= nil and sequenceId > pendingUserMessageAfterSequenceId then
					found = true
					break
				end
			end
		end
		if not found then
			isAwaitingUserMessageEcho = true
			local message = {
				kind = "user_message",
				id = if sessionId ~= nil then `{sessionId}{chatTypes.PENDING_USER_MESSAGE_ID_SUFFIX}` else nil,
				text = pendingUserMessage or "",
				images = pendingUserImages,
				resourceAttachments = pendingUserResourceAttachments,
			}
			table.insert(messages, message)
		end
	end

	local liveAssistantMessage = data.liveAssistantMessage
	local message = messages[#messages]
	local flag2 = message ~= nil and message.kind == "assistant_turn"

	if flag2 then
		local messageStartSequenceId = message.startSequenceId
		flag2 = messageStartSequenceId == nil or messageStartSequenceId > (data.pendingUserMessageAfterSequenceId or -1)
	end
	if liveAssistantMessage ~= nil and not flag2 then
		local text = if sessionId ~= nil then `{sessionId}:live` else nil
		table.insert(messages, {
			kind = "assistant_turn",
			id = text,
			isDone = false,
			turnKey = text,
			loading = if liveAssistantMessage.setupErrorText == nil then true else nil,
			setupErrorText = liveAssistantMessage.setupErrorText,
			universeId = data.universeId,
			turnFeedbackIds = {},
		})
	end

	return {
		messages = messages,
		includesPublishTool = includesPublishTool,
		activeTurnItemIndex = activeTurnItemIndex,
		activeTurnState = activeTurnState,
		activeTurnStartSequenceId = startSequenceId,
		activeTurnSequenceIds = sequenceIds,
		hasOpenTurn = hasOpenTurn,
		openTurnState = turnState,
		openTurnStartSequenceId = startSequenceId2,
		openTurnSequenceIds = sequenceIds2,
		cancelledTurnEnded = cancelledTurnEnded,
		latestDoneTurnStartSequenceId = latestDoneTurnStartSequenceId,
		subagentTaskState = subagentTaskState,
		isAwaitingUserMessageEcho = isAwaitingUserMessageEcho,
		latestSequenceId = latestSequenceId,
	}
end

return parseSessionStream