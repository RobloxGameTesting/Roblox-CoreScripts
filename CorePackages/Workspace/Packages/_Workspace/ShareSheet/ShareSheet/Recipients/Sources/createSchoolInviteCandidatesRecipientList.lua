local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local SchoolInviteCandidates = require(parent.SchoolInviteCandidates)
local Signals = require(parent.Signals)
local ListRecipientsStatus = require(ShareSheet.Recipients.ListRecipientsStatus)
local Types = require(ShareSheet.Types)
local createFriendRecipientList = require(script.Parent.createFriendRecipientList)

local function createSchoolInviteCandidatesRecipientList()
	local currentUserId = LocalUserIdStore.getCurrentUserId(false)
	assert(currentUserId ~= "", "School invite candidates require a local user id")
	local inviteCandidatesStore = SchoolInviteCandidates.getInviteCandidatesStore(false)
	local inviteCandidates = inviteCandidatesStore.getInviteCandidates(currentUserId)

	local computed = Signals.createComputed(function(p)
		local data = inviteCandidates.data(p)
		local userIds = {}
		if data ~= nil then
			for _, v in data do
				table.insert(userIds, v.userId)
			end
		end
		return {
			userIds = userIds,
			status = if inviteCandidates.status(p) == "Failed"
				then ListRecipientsStatus.Failed
				elseif data == nil then ListRecipientsStatus.Loading
				else ListRecipientsStatus.Ready,
			nextPageToken = nil,
			isFetchingNextPage = false,
		}
	end)

	return createFriendRecipientList({
		getPage = computed,
		fetchNextPage = function() end,

		refresh = function()
			inviteCandidatesStore.getInviteCandidates(currentUserId)
		end,
	})
end

return createSchoolInviteCandidatesRecipientList