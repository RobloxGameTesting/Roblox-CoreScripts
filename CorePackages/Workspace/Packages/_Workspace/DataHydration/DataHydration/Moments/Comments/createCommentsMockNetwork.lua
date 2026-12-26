local HttpService = game:GetService("HttpService")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local MomentsTypes = require(parent.MomentsTypes)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local isCanonicalNonzeroUuid = require(DataHydration.Moments.Util.isCanonicalNonzeroUuid)
local CommentFixtures = require(script.Parent.CommentFixtures)
local MockCommentsPages = require(script.Parent.MockCommentsPages)

local function parseQuery(url: string)
	local query = {}
	local start = string.find(url, "?", 1, true)
	if start == nil then
		return query
	end
	for text in string.gmatch(string.sub(url, start + 1), "[^&]+") do
		local match, match2 = string.match(text, "([^=]+)=?(.*)")
		if match ~= nil then
			query[match] = match2 or ""
		end
	end
	return query
end

local function feedItemIdFromCommentsUrl(url: string) -- 3 equivalent calls inferred from this helper
	local result = string.match(url, "/moments/([^/]+)/comments")
	return result or "feed-1"
end

local function commentIdFromDeleteUrl(url: string) -- 2 equivalent calls inferred from this helper
	return string.match(url, "/comments/([^/?]+)$")
end

local function reactionIdsFromUrl(url: string) -- 1 equivalent call inferred from this helper
	return string.match(url, "/moments/([^/]+)/comments/([^/]+)/reactions$")
end

local function commentKey(a: string, b: string): string -- 8 equivalent calls inferred from this helper
	return `{a}:{b}`
end

local function decodeBody(body)
	if type(body) ~= "string" or body == "" then
		return {}
	end
	local success, result = pcall(HttpService.JSONDecode, HttpService, body)
	if success then
		return result
	end
	return {}
end

local function json(statusCode: number, value, headers) -- 16 equivalent calls inferred from this helper
	return {
		statusCode = statusCode,
		headers = headers,
		responseBody = if value ~= nil then HttpService:JSONEncode(value) else nil,
	}
end

local function toApiComment(data)
	return {
		commentId = data.commentId,
		feedItemId = data.feedItemId,
		authorUserId = if data.author ~= nil then data.author.userId else nil,
		text = data.text,
		translatedText = data.translatedText,
		createdAt = data.createdAt,
		isAuthoredByViewer = data.isAuthoredByViewer,
		reactions = data.reactions,
	}
end

local function cloneReactions(reaction)
	local counts = table.create(#reaction.counts)
	for _, count in reaction.counts do
		table.insert(counts, table.clone(count))
	end
	return {
		counts = counts,
		userReaction = if reaction.userReaction ~= nil then table.clone(reaction.userReaction) else nil,
	}
end

local function scheduleDelay(duration: number, callback)
	local thread = task.delay(duration, callback)
	return function()
		if coroutine.status(thread) == "suspended" then
			task.cancel(thread)
		end
	end
end

local function createCommentsMockNetwork(options)
	local options2 = options or {}
	local unixTimestamp = DateTime.now().UnixTimestamp
	local comments = {}
	local dict = {}
	local set = {}
	local dict2 = {}
	local reactions = {}

	local function indexVisibleComment(p) -- 4 equivalent calls inferred from this helper
		local v = dict2[p.feedItemId]
		if v == nil then
			v = {}
			dict2[p.feedItemId] = v
		end
		v[p.commentId] = p
	end

	local function visibleComment(a: string, b: string) -- 2 equivalent calls inferred from this helper
		local entry = dict2[a]
		if entry == nil or set[commentKey(a, b)] then -- inferred equivalent call
			return nil
		end
		return entry[b]
	end

	for _, v in {
		CommentFixtures.REACTION_IDS.feedItemId,
		CommentFixtures.REACTION_IDS.otherFeedItemId,
	} do
		local reactionPage = MockCommentsPages.reactionPage(v, unixTimestamp)
		for _, comment in reactionPage.comments do
			indexVisibleComment(comment) -- inferred equivalent call
		end
	end

	local function findComment(p: string, commentId: string)
		if set[commentKey(p, commentId)] then -- inferred equivalent call
			return nil
		end
		local visibleComment2 = visibleComment(p, commentId) -- inferred equivalent call
		if visibleComment2 ~= nil then
			return visibleComment2
		end
		for _, v in { "", MockCommentsPages.EMPTY_HAS_MORE_CURSOR, MockCommentsPages.PAGE_3_CURSOR } do
			local pageForCursor = MockCommentsPages.pageForCursor(p, v, unixTimestamp)
			for _, comment in pageForCursor.comments do
				if comment.commentId == commentId then
					return comment
				end
			end
		end
		return nil
	end

	local function pageWithMutations(key: string, cursor: string?, data)
		local list = {}

		if cursor == nil or cursor == "" then
			local entry = dict[key]
			if entry ~= nil then
				for _, v in entry do
					if not set[commentKey(v.feedItemId, v.commentId)] then -- inferred equivalent call
						table.insert(list, v)
					end
				end
			end
		end

		for _, comment in data.comments do
			if not set[commentKey(comment.feedItemId, comment.commentId)] then -- inferred equivalent call
				table.insert(list, comment)
			end
		end

		local comments = {}
		for _, item in list do
			indexVisibleComment(item) -- inferred equivalent call
			local apiComment = toApiComment(item)
			local reaction = reactions[commentKey(item.feedItemId, item.commentId)] -- inferred equivalent call
				or (options2.reactionProjectionsByCommentId or {})[item.commentId]
			if reaction ~= nil then
				apiComment.reactions = cloneReactions(reaction)
			end
			table.insert(comments, apiComment)
		end

		return {
			comments = comments,
			nextCursor = data.nextCursor,
			hasMore = data.hasMore,
		}
	end

	local mockNetwork = HttpClient.createMockNetwork({
		routes = {
			{
				pattern = "/reactions",
				respond = function(data)
					local v, v2 = reactionIdsFromUrl(data.url) -- inferred equivalent call
					local body = decodeBody(data.body)
					if
						v == nil
						or v2 == nil
						or not isCanonicalNonzeroUuid(v)
						or not isCanonicalNonzeroUuid(v2)
						or body.reactionType ~= "thumbsup"
						or not isCanonicalNonzeroUuid(body.emoteId)
					then
						return json(400, { errorCode = "InvalidRequest", message = "invalid reaction request" }) -- inferred equivalent call
					end
					local visibleComment2 = visibleComment(v, v2) -- inferred equivalent call
					if visibleComment2 == nil then
						return json(404, { -- inferred equivalent call
							errorCode = "CommentNotFound",
							message = "comment was not found for the requested moment",
						})
					end

					local reactionOutcome = options2.reactionOutcome or "success"
					if reactionOutcome == "timeout" then
						error("createCommentsMockNetwork: simulated reaction timeout")
					end
					if reactionOutcome == "ViewerNotEligibleToReact" then
						return json(403, CommentFixtures.ERRORS.ViewerNotEligibleToReact) -- inferred equivalent call
					end
					if reactionOutcome == "RateLimited" then
						return json(429, CommentFixtures.ERRORS.RateLimited, { -- inferred equivalent call
							["retry-after"] = options2.reactionRetryAfter or "10",
						})
					end
					local key = commentKey(v, v2) -- inferred equivalent call
					local reaction = reactions[key]
						or (options2.reactionProjectionsByCommentId or {})[v2]
						or visibleComment2.reactions
						or { counts = {} }
					local reactions2 = cloneReactions(reaction)
					local emoteId
					if reactions2.userReaction ~= nil then
						emoteId = reactions2.userReaction.emoteId
					end

					if data.method == "PUT" then
						if emoteId ~= nil and emoteId ~= body.emoteId then
							return json(409, { -- inferred equivalent call
								errorCode = "ReactionTypeConflict",
								message = "a different reaction is selected",
							})
						end
						if emoteId == nil then
							local flag = false
							for _, count in reactions2.counts do
								if count.emoteId == body.emoteId then
									count.count += 1
									flag = true
								end
							end
							if not flag then
								table.insert(reactions2.counts, {
									emoteId = body.emoteId,
									count = 1,
								})
							end
							reactions2.userReaction = { emoteId = body.emoteId }
						end
					elseif data.method == "DELETE" then
						if emoteId == body.emoteId then
							for _, count in reactions2.counts do
								if count.emoteId == body.emoteId then
									count.count = math.max(0, count.count - 1)
								end
							end
							reactions2.userReaction = nil
						end
					else
						return json(405, { -- inferred equivalent call
							errorCode = "CommentsUnavailable",
							message = `unsupported reaction method {data.method}`,
						})
					end

					reactions[key] = reactions2
					return { statusCode = 204, responseBody = nil }
				end,
			},
			{
				pattern = "/comments",
				respond = function(data)
					local method = data.method
					if method == "GET" then
						local result = feedItemIdFromCommentsUrl(data.url) -- inferred equivalent call
						local commentId = commentIdFromDeleteUrl(data.url) -- inferred equivalent call
						if commentId ~= nil then
							local comment = findComment(result, commentId)
							if comment == nil then
								return json(404, { -- inferred equivalent call
									errorCode = "CommentNotFound",
									message = "comment was not found for the requested moment",
								})
							end
							indexVisibleComment(comment) -- inferred equivalent call

							local apiComment = toApiComment(comment)
							local reaction = reactions[commentKey(result, commentId)] -- inferred equivalent call
								or (options2.reactionProjectionsByCommentId or {})[commentId]
							if reaction ~= nil then
								apiComment.reactions = cloneReactions(reaction)
							end
							return json(200, apiComment) -- inferred equivalent call
						end
						local query = parseQuery(data.url)
						local pageForCursor = MockCommentsPages.pageForCursor(result, query.cursor, unixTimestamp)
						return json(200, pageWithMutations(result, query.cursor, pageForCursor)) -- inferred equivalent call
					end

					if method == "POST" then
						local body = decodeBody(data.body)
						local clientRequestId = body.clientRequestId
						local feedItemId = feedItemIdFromCommentsUrl(data.url) -- inferred equivalent call
						local text
						if type(clientRequestId) == "string" then
							text = `{feedItemId}:{clientRequestId}`
						end

						local postOutcome = options2.postOutcome or "success"
						if postOutcome == "timeout" then
							error("createCommentsMockNetwork: simulated timeout")
						end
						if postOutcome == "TextFilterRejected" then
							return json(422, CommentFixtures.ERRORS.TextFilterRejected) -- inferred equivalent call
						end
						if postOutcome == "RateLimited" then
							return json(429, CommentFixtures.ERRORS.RateLimited) -- inferred equivalent call
						end

						if text ~= nil and comments[text] ~= nil then
							return json(200, toApiComment(comments[text])) -- inferred equivalent call
						end

						local clone = table.clone(CommentFixtures.AUTHORS.roblox)
						clone.userId = options2.postAuthorUserId or clone.userId
						local comment = CommentFixtures.makeComment({
							commentId = `posted-{feedItemId}-{clientRequestId or HttpService:GenerateGUID(false)}`,
							feedItemId = feedItemId,
							text = if type(body.text) == "string" then body.text else "",
							createdAt = DateTime.now():ToIsoDate(),
							isAuthoredByViewer = true,
							author = clone,
						})
						if text ~= nil then
							comments[text] = comment
						end
						local list = dict[feedItemId] or {}
						table.insert(list, 1, comment)
						dict[feedItemId] = list
						indexVisibleComment(comment) -- inferred equivalent call
						if postOutcome == "replay" then
							return json(200, toApiComment(comment)) -- inferred equivalent call
						end
						return json(201, toApiComment(comment)) -- inferred equivalent call
					end

					if method == "DELETE" then
						local result = feedItemIdFromCommentsUrl(data.url) -- inferred equivalent call
						local result2 = commentIdFromDeleteUrl(data.url) -- inferred equivalent call
						if result2 == nil then
							return json(405, { -- inferred equivalent call
								errorCode = "CommentsUnavailable",
								message = "invalid author-comment DELETE path",
							})
						end
						local key = commentKey(result, result2) -- inferred equivalent call
						set[key] = true
						local entry = dict2[result]
						if entry ~= nil then
							entry[result2] = nil
						end
						return { statusCode = 204, responseBody = nil }
					end

					return json(405, { -- inferred equivalent call
						errorCode = "CommentsUnavailable",
						message = `unsupported method {method}`,
					})
				end,
			},
		},
	})

	local function latencyForRequest(p) -- 1 equivalent call inferred from this helper
		if string.find(p.url, "/reactions", 1, true) then
			return options2.reactionLatencySeconds or options2.latencySeconds
		end
		local method = p.method
		if method == "GET" then
			return options2.fetchLatencySeconds or options2.latencySeconds
		end
		if method == "POST" then
			return options2.postLatencySeconds or options2.latencySeconds
		end
		return options2.latencySeconds
	end

	return {
		request = function(url, callback)
			local result = latencyForRequest(url) -- inferred equivalent call
			if type(result) ~= "number" or result <= 0 then
				return mockNetwork.request(url, callback)
			end

			local flag = false
			local fn
			local fn2 = (options2.schedule or scheduleDelay)(result, function()
				if not flag then
					fn = mockNetwork.request(url, callback)
				end
			end)

			return function()
				if flag then
					return
				end
				flag = true
				fn2()
				if fn ~= nil then
					fn()
				end
			end
		end,
	}
end

return createCommentsMockNetwork