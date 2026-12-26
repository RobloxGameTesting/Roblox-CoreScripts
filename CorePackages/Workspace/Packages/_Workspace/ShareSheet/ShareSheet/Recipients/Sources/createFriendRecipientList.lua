local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Signals = require(parent.Signals)
local Recipient = require(ShareSheet.Recipients.Recipient)
local Types = require(ShareSheet.Types)

local function validateUserId(userId: string) -- 1 equivalent call inferred from this helper
	if (tonumber(userId) or 0) <= 0 then
		error(`Friends returned an invalid user id: {userId}`)
	end
end

local function areSameRecipients(list, list2): boolean
	if #list ~= #list2 then
		return false
	end
	for k, item in list do
		if list2[k] ~= item then
			return false
		end
	end
	return true
end

local function createFriendRecipientList(data)
	local recipientsByUserId = {}

	local computed = Signals.createComputed(function(p)
		local page = data.getPage(p)
		local recipients = {}
		local userIdSet = {}
		for _, userId in page.userIds do
			validateUserId(userId) -- inferred equivalent call

			if userIdSet[userId] then
				error(`Duplicate user id in the friends page: {userId}`)
			end
			userIdSet[userId] = true
			local recipient = recipientsByUserId[userId] or Recipient.fromUserId(userId)
			recipientsByUserId[userId] = recipient
			table.insert(recipients, recipient)
		end
		return recipients
	end, areSameRecipients)

	local computed2 = Signals.createComputed(function(p)
		local page = data.getPage(p)
		return {
			recipients = computed(p),
			status = page.status,
			nextPageToken = page.nextPageToken,
			isFetchingNextPage = page.isFetchingNextPage,
		}
	end)

	return {
		getResult = computed2,
		refresh = data.refresh,
		search = data.search,
		loadMore = function(nextPageToken: string)
			local result = computed2(false)
			if result.nextPageToken == nextPageToken and not result.isFetchingNextPage then
				data.fetchNextPage()
			end
		end,
	}
end

return createFriendRecipientList