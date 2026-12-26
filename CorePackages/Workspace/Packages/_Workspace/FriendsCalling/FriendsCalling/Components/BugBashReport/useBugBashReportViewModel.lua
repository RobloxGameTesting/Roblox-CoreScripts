local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Players = game:GetService("Players")

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local FFlagFriendsCallingBugBashReportInChat = require(FriendsCalling.Flags.FFlagFriendsCallingBugBashReportInChat)

local GetBugBashReportStore =
	if FFlagFriendsCallingBugBashReportInChat then require(FriendsCalling.Stores.GetBugBashReportStore) else nil

local GetRecentCallsStore = require(FriendsCalling.Stores.GetRecentCallsStore)
local Logger = require(FriendsCalling.Logger)
local getBugBashParticipants = require(FriendsCalling.Utils.getBugBashParticipants)
local getLocalUserId = require(FriendsCalling.Utils.getLocalUserId)
local submitBugBashReport = require(FriendsCalling.Utils.submitBugBashReport)
local BugBashReportView = require(script.Parent.BugBashReportView)

local useSignalState = SignalsReact.useSignalState

local byRole = {
	caller = "Caller",
	callee = "Callee",
}

local function useBugBashReportViewModel(data)
	local signalState = useSignalState(GetRecentCallsStore(false).getRecentCalls)
	local state, setState = React.useState(false)

	local bugBashReportStore =
		if FFlagFriendsCallingBugBashReportInChat and GetBugBashReportStore then GetBugBashReportStore(false) else nil

	local signalState2
	if FFlagFriendsCallingBugBashReportInChat and bugBashReportStore then
		signalState2 = useSignalState(bugBashReportStore.getIsOpen)
	else
		signalState2 = false
	end

	local isOpen = if FFlagFriendsCallingBugBashReportInChat then signalState2 else state
	local description, setDescription = React.useState("")
	local state2, setState2 = React.useState({})
	local submittedReportId, setSubmittedReportId = React.useState(nil)
	local errorText, setErrorText = React.useState(nil)

	local localUserId = getLocalUserId()

	local recentCalls = {}
	for _, recentCall in signalState do
		if recentCall.localUserId == localUserId then
			table.insert(recentCalls, recentCall)
		end
	end
	local bugBashParticipants = getBugBashParticipants(recentCalls, localUserId)

	local participants = {}
	for _, bugBashParticipant in bugBashParticipants do
		local userId = bugBashParticipant.userId
		local v = byRole[bugBashParticipant.role]
		if bugBashParticipant.status ~= "" then
			v = `{v} · {bugBashParticipant.status}`
		end
		table.insert(participants, {
			userId = userId,
			label = bugBashParticipant.name,
			hint = `{v} · {bugBashParticipant.callId}`,
			isChecked = state2[userId] == true,
			onToggled = function()
				setState2(function(byUserId)
					local clone = table.clone(byUserId)
					if byUserId[userId] then
						clone[userId] = nil
					else
						clone[userId] = true
					end
					return clone
				end)
			end,
		})
	end

	local onOpen = React.useCallback(function()
		setSubmittedReportId(nil)
		setErrorText(nil)
		setState(true)
	end, {})

	local onClose = React.useCallback(function()
		if FFlagFriendsCallingBugBashReportInChat and bugBashReportStore then
			setSubmittedReportId(nil)
			setErrorText(nil)
			bugBashReportStore.close()
		else
			setState(false)
		end
	end, { bugBashReportStore })

	local function onSubmit()
		local reportedUserIds = {}
		for _, bugBashParticipant in bugBashParticipants do
			if state2[bugBashParticipant.userId] then
				table.insert(reportedUserIds, bugBashParticipant.userId)
			end
		end
		local localPlayer = Players.LocalPlayer
		local success, result = pcall(
			submitBugBashReport,
			data.logReporterService or game:GetService("LogReporterService"),
			{
				description = description,
				userId = localUserId,
				username = if localPlayer then localPlayer.Name else nil,
				isInExperience = data.isInExperience,
				recentCalls = recentCalls,
				reportedUserIds = reportedUserIds,
			}
		)

		if success then
			Logger:info("{} - submitted bug bash report {}: {}", script.Name, result.reportId, result.logUrl)
			setSubmittedReportId(result.reportId)
			setErrorText(nil)
			setDescription("")
			setState2({})
		else
			Logger:warning("{} - bug bash report failed: {}", script.Name, tostring(result))
			setErrorText("Couldn't send the report. Try again.")
		end
	end

	return {
		displayOrder = data.displayOrder,
		isAutoFocusRoot = data.isInExperience,
		isOpen = isOpen,
		onOpen = onOpen,
		onClose = onClose,
		description = description,
		onDescriptionChanged = setDescription,
		recentCallCount = #recentCalls,
		participants = participants,
		onSubmit = onSubmit,
		submittedReportId = submittedReportId,
		errorText = errorText,
	}
end

return useBugBashReportViewModel