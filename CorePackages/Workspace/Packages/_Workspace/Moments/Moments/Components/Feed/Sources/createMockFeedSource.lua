local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local MomentsMomentFixtures = require(parent.DataHydration.MomentsMomentFixtures)

local function createMockFeedSource(options)
	local options2 = options or {}
	local pageSize = options2.pageSize or 5
	local total = options2.total
	local latencySeconds = options2.latencySeconds or 0
	local failAfterPages = options2.failAfterPages
	local deferred = options2.deferred == true

	local count = 0

	local threads = {}

	local function buildPage(p: number)
		local v = if total ~= nil then math.max(total - (p - 1), 0) else pageSize
		local min = math.min(pageSize, v)
		local sum = p + min
		local flag = total == nil or sum <= total
		return {
			items = MomentsMomentFixtures.buildMomentFeedItems(p, min),
			nextCursor = if flag then sum else nil,
		}
	end

	local function fetchAsync(value: number?)
		local v = value or 1
		count += 1
		local v2 = count

		if deferred then
			table.insert(threads, coroutine.running())
			local success, result = coroutine.yield()
			if not success then
				error(result or "mock feed source fetch rejected")
			end
		else
			if latencySeconds > 0 then
				task.wait(latencySeconds)
			end
			if failAfterPages ~= nil and v2 > failAfterPages then
				error(`mock feed source failed on page {v2}`)
			end
		end

		return buildPage(v)
	end

	local function getPendingCount()
		return #threads
	end

	local function resolveNext()
		local thread = table.remove(threads, 1)
		if thread ~= nil then
			local success, result = coroutine.resume(thread, true)
			if not success then
				error(result)
			end
		end
	end

	local function rejectNext(state: string?)
		local thread = table.remove(threads, 1)
		if thread ~= nil then
			local success, result = coroutine.resume(thread, false, state)
			if not success then
				error(result)
			end
		end
	end

	local function dispose() end

	return {
		fetchAsync = fetchAsync,
		id = options2.id or "mock",
		recommendationSource = options2.recommendationSource or "Trending",
		endsWithCaughtUp = options2.endsWithCaughtUp,
		dispose = dispose,
		getPendingCount = getPendingCount,
		resolveNext = resolveNext,
		rejectNext = rejectNext,
	}
end

return createMockFeedSource