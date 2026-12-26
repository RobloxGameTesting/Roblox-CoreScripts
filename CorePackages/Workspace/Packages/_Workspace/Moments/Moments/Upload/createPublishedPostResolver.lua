local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)
local Promise = require(parent.Promise)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentsGetMomentsUserStore = require(parent.DataHydration.MomentsGetMomentsUserStore)
local getLocalUserId = require(Moments.Utils.getLocalUserId)
local shouldShowMomentInFeed = require(Moments.Stores.GetMomentsStore.shouldShowMomentInFeed)
local postLifecycleSubscription = require(script.Parent.postLifecycleSubscription)

game:DefineFastInt("MomentsPublishedPostPollIntervalSeconds", 10)
game:DefineFastInt("MomentsPublishedPostMaxPollAttempts", 30)

local logger
local function getLogger() -- 15 equivalent calls inferred from this helper
	if logger == nil then
		logger = require(parent.Loggers).Logger:new("Moments.Upload")
	end
	return logger
end

local count = 0

local function waitForLifecycleChange(wakeVersion: number, currentLocalUserId: number, timeLeft: number, wait): boolean
	local function fn() end
	local thread
	local promise = Promise.new(function(resolve)
		fn = Signals.createEffect(function(p)
			if postLifecycleSubscription.getWakeVersion(p, currentLocalUserId) ~= wakeVersion and thread == nil then
				thread = task.defer(function()
					thread = nil
					resolve(true)
				end)
			end
		end)
	end)
	local promise2 = Promise.new(function(resolve)
		wait(timeLeft)
		resolve(false)
	end)
	local _, v = Promise.race({ promise, promise2 }):await()
	fn()
	if thread ~= nil then
		task.cancel(thread)
	end
	return v == true
end

local function fetchPage(userStore, currentLocalUserId: number, p: string?) -- 3 equivalent calls inferred from this helper
	local success, result = userStore.getFreshUserMoments(currentLocalUserId, p):await()
	return if success then result else nil
end

local function addToSnapshot(p, page)
	for _, moment in page.moments do
		p.knownMomentIds[moment.momentId] = true
		local feedItemId = moment.recommendationMetadata.feedItemId
		if feedItemId ~= nil then
			p.knownMomentIds[feedItemId] = true
		end
	end
	local excludedMomentIds = page.excludedMomentIds or {}
	for _, excludedMomentId in excludedMomentIds do
		p.knownMomentIds[excludedMomentId] = true
	end
end

local function isKnown(result, moment): boolean -- 1 equivalent call inferred from this helper
	local feedItemId = moment.recommendationMetadata.feedItemId
	return result.knownMomentIds[moment.momentId] == true
		or feedItemId ~= nil and result.knownMomentIds[feedItemId] == true
end

local function trim(value: string?) -- 3 equivalent calls inferred from this helper
	return string.match(value or "", "^%s*(.-)%s*$") or ""
end

local function textMatches(value: string?, value2: string?): boolean
	local trimmed = trim(value) -- inferred equivalent call
	local trimmed2 = trim(value2) -- inferred equivalent call
	if trimmed == trimmed2 then
		return true
	end
	local result = utf8.len(trimmed)
	if result == nil or result ~= utf8.len(trimmed2) then
		return false
	end
	local codes = {}
	for _, code in utf8.codes(trimmed) do
		table.insert(codes, code)
	end
	local i = 0
	for _, code in utf8.codes(trimmed2) do
		i += 1
		if code ~= codes[i] and code ~= 35 then
			return false
		end
	end
	return true
end

local function getMusicAssetId(edits): number? -- 4 equivalent calls inferred from this helper
	local music = if edits ~= nil then edits.music else nil
	return if music ~= nil then tonumber(music.assetId) else nil
end

local function getOverlayTexts(edits)
	local texts = {}
	local textOverlays
	if edits ~= nil and edits.textOverlays ~= nil then
		textOverlays = edits.textOverlays
	else
		textOverlays = {}
	end
	for _, textOverlay in textOverlays do
		table.insert(texts, textOverlay.text)
	end
	return texts
end

local function getTextLength(description: string?) -- 2 equivalent calls inferred from this helper
	local textLength = utf8.len(trim(description)) -- inferred equivalent call
	return textLength
end

local function overlayTextsMatch(edits, edits2): boolean
	local overlayTexts = getOverlayTexts(edits)
	local overlayTexts2 = getOverlayTexts(edits2)
	if #overlayTexts ~= #overlayTexts2 then
		return false
	end
	for k, overlayText in overlayTexts do
		if not textMatches(overlayText, overlayTexts2[k]) then
			return false
		end
	end
	return true
end

local function isKnownPlace(placeId: number?): boolean -- 2 equivalent calls inferred from this helper
	return placeId ~= nil and placeId > 0
end

local function placeMatches(placeId: number?, placeId2: number?): boolean -- 1 equivalent call inferred from this helper
	return not isKnownPlace(placeId) or not isKnownPlace(placeId2) or placeId == placeId2 -- inferred equivalent call
end

local function evaluate(moment, position: number, data)
	local metadata = moment.metadata
	return {
		moment = moment,
		position = position,
		visible = shouldShowMomentInFeed(moment),

		captureType = metadata.captureType == data.captureType,
		caption = textMatches(data.description, metadata.description),
		music = getMusicAssetId(data.edits) == getMusicAssetId(metadata.edits), -- inferred equivalent call
		overlays = overlayTextsMatch(data.edits, metadata.edits),
		place = placeMatches(data.placeId, metadata.placeId), -- inferred equivalent call
	}
end

local function isMatch(data) -- 2 equivalent calls inferred from this helper
	return data.visible and data.captureType and data.caption and data.music and data.overlays and data.place
end

local function findPublishedPost(page, result, data)
	local foundMoment
	local result2 = {}
	for k, moment in page.moments do
		if isKnown(result, moment) then -- inferred equivalent call
			continue
		end
		local data2 = evaluate(moment, k, data)
		table.insert(result2, data2)

		if foundMoment == nil and isMatch(data2) then -- inferred equivalent call
			foundMoment = moment
		end
	end

	return foundMoment, result2
end

local function logIds(p: string, list)
	for i = 1, #list, 6 do
		local min = math.min(i + 6 - 1, #list)
		getLogger():debug("event={} from={} ids=[{}]", p, tostring(i), table.concat(list, ",", i, min)) -- inferred equivalent call
	end
end

local function logSnapshotPage(currentCount: number, p: number, page)
	local excludedMomentIds = page.excludedMomentIds or {}
	getLogger():debug( -- inferred equivalent call
		"event=published_post_snapshot_page resolverId={} page={} moments={} excluded={} hasNext={}",
		tostring(currentCount),
		tostring(p),
		tostring(#page.moments),
		tostring(#excludedMomentIds),
		tostring(page.nextCursor ~= nil)
	)
	local texts = {}
	for _, moment in page.moments do
		table.insert(texts, `{moment.momentId}:{moment.assetId}`)
	end
	logIds("published_post_snapshot_moments", texts)
	logIds("published_post_snapshot_excluded", excludedMomentIds)
end

local function logExpectation(data)
	getLogger():debug( -- inferred equivalent call
		"event=published_post_expectation captureType={} captionLength={} musicAssetId={} overlayCount={} placeId={}",
		data.captureType.Name,
		tostring(getTextLength(data.description)), -- inferred equivalent call
		tostring(getMusicAssetId(data.edits)), -- inferred equivalent call
		tostring(#getOverlayTexts(data.edits)),
		tostring(data.placeId)
	)
end

local function logCandidate(count: number, data)
	local moment = data.moment
	local metadata = moment.metadata
	getLogger():debug( -- inferred equivalent call
		"event=published_post_candidate attempt={} position={} momentId={} feedItemId={} assetId={} status={} matched={} visible={} captureType={} caption={} music={} overlays={} place={} storedCaptureType={} storedCaptionLength={} storedMusicAssetId={} storedOverlayCount={} storedPlaceId={}",
		tostring(count),
		tostring(data.position),
		moment.momentId,
		tostring(moment.recommendationMetadata.feedItemId),
		tostring(moment.assetId),
		tostring(moment.status),
		tostring(isMatch(data)), -- inferred equivalent call
		tostring(data.visible),
		tostring(data.captureType),
		tostring(data.caption),
		tostring(data.music),
		tostring(data.overlays),
		tostring(data.place),
		metadata.captureType.Name,
		tostring(getTextLength(metadata.description)), -- inferred equivalent call
		tostring(getMusicAssetId(metadata.edits)), -- inferred equivalent call
		tostring(#getOverlayTexts(metadata.edits)),
		tostring(metadata.placeId)
	)
end

local function createPublishedPostResolver(data, options)
	local options2 = options or {}
	local userStore = if options2.userStore ~= nil then options2.userStore else MomentsGetMomentsUserStore(false)

	local wait = options2.wait or function(duration: number)
		task.wait(duration)
	end

	local currentCount = 0
	local localUserId
	local promise

	local function isCurrent(): boolean -- 1 equivalent call inferred from this helper
		return currentCount ~= 0 and currentCount == count
	end

	local function takeSnapshot(currentLocalUserId: number)
		local page
		for i = 1, 3 do
			if i > 1 then
				wait(2)
			end
			page = fetchPage(userStore, currentLocalUserId) -- inferred equivalent call
			if page ~= nil then
				break
			end
			getLogger():debug( -- inferred equivalent call
				"event=published_post_snapshot_read_failed resolverId={} attempt={}",
				tostring(currentCount),
				tostring(i)
			)
		end
		if page == nil then
			return nil
		end

		local v = { knownMomentIds = {} }
		addToSnapshot(v, page)
		logSnapshotPage(currentCount, 1, page)

		local nextCursor = page.nextCursor
		for i = 2, 3 do
			if nextCursor == nil then
				break
			end
			local page2 = fetchPage(userStore, currentLocalUserId, nextCursor) -- inferred equivalent call
			if page2 == nil then
				break
			end
			addToSnapshot(v, page2)
			logSnapshotPage(currentCount, i, page2)

			nextCursor = if page2.nextCursor ~= nextCursor then page2.nextCursor else nil
		end
		return v
	end

	local function captureSnapshot()
		count += 1
		currentCount = count

		if options2.getLocalUserId ~= nil then
			localUserId = options2.getLocalUserId()
		else
			localUserId = getLocalUserId()
		end

		getLogger():debug( -- inferred equivalent call
			"event=published_post_snapshot_started resolverId={} hasUser={}",
			tostring(currentCount),
			tostring(localUserId ~= nil)
		)
		logExpectation(data)

		local currentLocalUserId = localUserId
		promise = Promise.new(function(resolve)
			resolve(if currentLocalUserId ~= nil then takeSnapshot(currentLocalUserId) else nil)
		end)
	end

	local function resolve(momentId: string?, callback)
		if promise == nil then
			getLogger():debug("event=published_post_unresolved reason=no_snapshot_started") -- inferred equivalent call
			return nil
		end
		local success, result = promise:await()
		local currentLocalUserId = localUserId

		if not success or result == nil or currentLocalUserId == nil then
			getLogger():debug( -- inferred equivalent call
				"event=published_post_unresolved resolverId={} reason=snapshot_unavailable",
				tostring(currentCount)
			)
			return nil
		end

		local momentsPublishedPostPollIntervalSeconds = game:GetFastInt("MomentsPublishedPostPollIntervalSeconds")
		local momentsPublishedPostMaxPollAttempts = game:GetFastInt("MomentsPublishedPostMaxPollAttempts")
		getLogger():debug( -- inferred equivalent call
			"event=published_post_polling resolverId={} intervalSeconds={} maxAttempts={}",
			tostring(currentCount),
			tostring(momentsPublishedPostPollIntervalSeconds),
			tostring(momentsPublishedPostMaxPollAttempts)
		)
		local v = SharedFlags.FFlagMomentsOptimisticProfilePending and momentId ~= nil

		local wakeVersion = if v then postLifecycleSubscription.getWakeVersion(false, currentLocalUserId) else 0

		local endTime = os.clock() + momentsPublishedPostPollIntervalSeconds
		local count = 0
		local count2 = 0

		local v2 = false
		local callback2 = callback
		while count < momentsPublishedPostMaxPollAttempts or SharedFlags.FFlagMomentsPostFeedbackListener and v2 do
			if
				SharedFlags.FFlagMomentsPostFeedbackListener
				and count >= momentsPublishedPostMaxPollAttempts
				and callback2 ~= nil
			then
				callback2()
				callback2 = nil
			end
			if v then
				if
					count2 > 0
					and not waitForLifecycleChange(
						wakeVersion,
						currentLocalUserId,
						math.max(0, endTime - os.clock()),
						wait
					)
				then
					count += 1
					endTime = os.clock() + momentsPublishedPostPollIntervalSeconds
				end

				wakeVersion = postLifecycleSubscription.getWakeVersion(false, currentLocalUserId)
			else
				wait(momentsPublishedPostPollIntervalSeconds)
				count += 1
			end
			count2 += 1
			if not isCurrent() and (not SharedFlags.FFlagMomentsOptimisticProfilePending or momentId == nil) then -- inferred equivalent call
				getLogger():debug( -- inferred equivalent call
					"event=published_post_unresolved resolverId={} reason=superseded attempt={}",
					tostring(currentCount),
					tostring(count2)
				)
				return nil
			end
			if SharedFlags.FFlagMomentsOptimisticProfilePending and momentId ~= nil then
				local flag = false
				local pendingUserMoment = userStore.getPendingUserMoments(false)[currentLocalUserId] or {}
				for _, v3 in pendingUserMoment do
					if v3.moment.momentId == momentId then
						if v3.publishedMoment ~= nil then
							return v3.publishedMoment
						end

						if SharedFlags.FFlagMomentsPostFeedbackListener and v3.status == "Moderated" then
							getLogger():debug( -- inferred equivalent call
								"event=published_post_unresolved resolverId={} reason=moderated attempt={}",
								tostring(currentCount),
								tostring(count2)
							)
							return nil
						end
						flag = true
						v2 = SharedFlags.FFlagMomentsPostFeedbackListener
							and v3.correlationId ~= nil
							and not postLifecycleSubscription.hasPostOutcome(momentId)
						break
					end
				end
				if not flag then
					return nil
				end
			end
			local page = fetchPage(userStore, currentLocalUserId) -- inferred equivalent call
			if SharedFlags.FFlagMomentsOptimisticProfilePending and momentId ~= nil and page ~= nil then
				local idSet = {}

				local pendingUserMoment = userStore.getPendingUserMoments(false)[currentLocalUserId] or {}
				for _, v3 in pendingUserMoment do
					local publishedMoment = v3.publishedMoment
					if publishedMoment == nil then
						continue
					end
					if SharedFlags.FFlagMomentsPostFeedbackListener and v3.moment.momentId == momentId then
						return publishedMoment
					end
					idSet[publishedMoment.momentId] = true
					local feedItemId = publishedMoment.recommendationMetadata.feedItemId
					if feedItemId ~= nil and feedItemId ~= "" then
						idSet[feedItemId] = true
					end
				end

				local moments = {}
				for _, moment in page.moments do
					local feedItemId = moment.recommendationMetadata.feedItemId
					if not idSet[moment.momentId] and (feedItemId == nil or not idSet[feedItemId]) then
						table.insert(moments, moment)
					end
				end
				page = table.clone(page)
				page.moments = moments
			end
			if page == nil then
				getLogger():debug( -- inferred equivalent call
					"event=published_post_poll_read_failed resolverId={} attempt={}",
					tostring(currentCount),
					tostring(count2)
				)
			else
				local publishedPost, result2 = findPublishedPost(page, result, data)
				local excludedMomentIds = page.excludedMomentIds or {}
				getLogger():debug( -- inferred equivalent call
					"event=published_post_poll resolverId={} attempt={} moments={} excluded={} unknown={}",
					tostring(currentCount),
					tostring(count2),
					tostring(#page.moments),
					tostring(#excludedMomentIds),
					tostring(#result2)
				)
				for _, data2 in result2 do
					logCandidate(count2, data2)
				end
				if publishedPost ~= nil then
					if
						SharedFlags.FFlagMomentsOptimisticProfilePending
						and momentId ~= nil
						and not userStore.resolvePendingUserMoment(currentLocalUserId, momentId, publishedPost)
					then
						return nil
					end

					userStore.invalidateUser(currentLocalUserId)
					getLogger():debug( -- inferred equivalent call
						"event=published_post_resolved resolverId={} attempt={} momentId={} feedItemId={} assetId={}",
						tostring(currentCount),
						tostring(count2),
						publishedPost.momentId,
						tostring(publishedPost.recommendationMetadata.feedItemId),
						tostring(publishedPost.assetId)
					)
					return publishedPost
				end
			end
		end
		getLogger():debug( -- inferred equivalent call
			"event=published_post_unresolved resolverId={} reason=budget_exhausted attempts={}",
			tostring(currentCount),
			tostring(momentsPublishedPostMaxPollAttempts)
		)
		return nil
	end

	return {
		captureSnapshot = captureSnapshot,
		resolve = resolve,
		isCurrent = isCurrent,
	}
end

return createPublishedPostResolver