local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local DataHydrationUtils = require(parent.DataHydration.DataHydrationUtils)
local Friends = require(parent.DataHydration.Friends)
local Signals = require(parent.Signals)
local ListRecipientsStatus = require(ShareSheet.Recipients.ListRecipientsStatus)
local ShareSheetConstants = require(ShareSheet.ShareSheetConstants)
local Types = require(ShareSheet.Types)
local createFriendRecipientList = require(script.Parent.createFriendRecipientList)

local function createFriendsSearchRecipientList(query: string)
	local localPlayerUserId = DataHydrationUtils.getLocalPlayerUserId()
	local signal, fn = Signals.createSignal({
		userIds = {},
		status = ListRecipientsStatus.Loading,
		isFetchingNextPage = false,
	})

	local function fetchPage(cursor: string?)
		local result = signal(false)
		fn({
			userIds = result.userIds,
			status = if cursor or #result.userIds > 0 then ListRecipientsStatus.Ready else ListRecipientsStatus.Loading,
			nextPageToken = result.nextPageToken,
			isFetchingNextPage = cursor ~= nil,
		})
		Friends.Requests.SearchFriendsByQuery(localPlayerUserId, {
			query = query,
			limit = ShareSheetConstants.FIntShareSheetFriendsSearchPageSize,
			cursor = cursor,
		}):andThen(function(p)
			local clone = if cursor then table.clone(signal(false).userIds) else {}

			local set = {}
			for _, key in clone do
				set[key] = true
			end
			if p and p.PageItems then
				for _, pageItem in p.PageItems do
					local id = tostring(pageItem.id)
					if id ~= "-1" and not set[id] then
						set[id] = true
						table.insert(clone, id)
					end
				end
			end
			local nextCursor = if p then p.NextCursor else nil
			fn({
				userIds = clone,
				status = ListRecipientsStatus.Ready,
				nextPageToken = if nextCursor ~= "" then nextCursor else nil,
				isFetchingNextPage = false,
			})
		end)
			:catch(function()
				local result = signal(false)
				fn({
					userIds = result.userIds,
					status = ListRecipientsStatus.Failed,
					nextPageToken = result.nextPageToken,
					isFetchingNextPage = false,
				})
			end)
	end

	return createFriendRecipientList({
		getPage = signal,
		fetchNextPage = function()
			fetchPage(signal(false).nextPageToken)
		end,
		refresh = function()
			fetchPage(nil)
		end,
	})
end

local function createOneToOneFriendsRecipientList()
	local friendsStore = Friends.FriendsStore.get()
	local allFriends = friendsStore.GetAllFriends()
	local allFriendsStatus = friendsStore.GetAllFriendsStatus()

	local computed = Signals.createComputed(function(p)
		local result = allFriends(p)
		local result2 = allFriendsStatus(p)
		local isFailed = result2 == "Failed"
		local userIds = {}
		if result ~= nil then
			for _, friend in result.friends do
				if friend.id ~= "-1" then
					table.insert(userIds, friend.id)
				end
			end
		end
		return {
			userIds = userIds,
			status = if isFailed then ListRecipientsStatus.Failed
				elseif result == nil then ListRecipientsStatus.Loading
				else ListRecipientsStatus.Ready,
			nextPageToken = if result ~= nil and result.hasMore then result.nextCursor else nil,

			isFetchingNextPage = result ~= nil and result2 == "NotReady",
		}
	end)

	return createFriendRecipientList({
		getPage = computed,
		fetchNextPage = friendsStore.FetchMoreFriends,

		refresh = function() end,
		search = createFriendsSearchRecipientList,
	})
end

return createOneToOneFriendsRecipientList