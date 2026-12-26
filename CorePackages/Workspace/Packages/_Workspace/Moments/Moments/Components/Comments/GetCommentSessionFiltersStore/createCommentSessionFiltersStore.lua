local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local CommentCollectionTypes = require(script.Parent.Parent.GetCommentCollectionStore.CommentCollectionTypes)

local createSignal = Signals.createSignal

local options = {
	sessionHiddenCommentIds = {},
	recentlyBlockedAuthorIds = {},
}

local function createCommentSessionFiltersStore()
	local signal, fn = createSignal(options)

	local function reset()
		fn({
			sessionHiddenCommentIds = {},
			recentlyBlockedAuthorIds = {},
		})
	end

	local function hideCommentForSession(key: string)
		local result = signal(false)
		if result.sessionHiddenCommentIds[key] == true then
			return
		end
		local clone = table.clone(result.sessionHiddenCommentIds)
		clone[key] = true
		fn({
			sessionHiddenCommentIds = clone,
			recentlyBlockedAuthorIds = result.recentlyBlockedAuthorIds,
		})
	end

	local function markAuthorRecentlyBlocked(key: string)
		local result = signal(false)
		if result.recentlyBlockedAuthorIds[key] == true then
			return
		end
		local clone = table.clone(result.recentlyBlockedAuthorIds)
		clone[key] = true
		fn({
			sessionHiddenCommentIds = result.sessionHiddenCommentIds,
			recentlyBlockedAuthorIds = clone,
		})
	end

	local function unmarkAuthorRecentlyBlocked(key: string)
		local result = signal(false)
		if result.recentlyBlockedAuthorIds[key] ~= true then
			return
		end
		local clone = table.clone(result.recentlyBlockedAuthorIds)
		clone[key] = nil
		fn({
			sessionHiddenCommentIds = result.sessionHiddenCommentIds,
			recentlyBlockedAuthorIds = clone,
		})
	end

	local function isCommentSessionHidden(key: string): boolean
		return signal(false).sessionHiddenCommentIds[key] == true
	end

	local function isAuthorRecentlyBlocked(key: string): boolean
		return signal(false).recentlyBlockedAuthorIds[key] == true
	end

	return {
		getFilters = signal,
		reset = reset,
		hideCommentForSession = hideCommentForSession,
		markAuthorRecentlyBlocked = markAuthorRecentlyBlocked,
		unmarkAuthorRecentlyBlocked = unmarkAuthorRecentlyBlocked,
		isCommentSessionHidden = isCommentSessionHidden,
		isAuthorRecentlyBlocked = isAuthorRecentlyBlocked,
	}
end

return createCommentSessionFiltersStore