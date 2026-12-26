local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local AppChatNetworking = require(parent.AppChatNetworking)

local modalAction = {
	View = "RecordHasSeen",
	Close = "RecordDontShowAgain",
}

local dict = {
	[modalAction.View] = "record_has_seen",
	[modalAction.Close] = "record_dont_show_again",
}

local function toRecordedModalAction(value)
	return if typeof(value) == "string" then dict[value] else nil
end

return {
	ModalAction = modalAction,
	toRecordedModalAction = toRecordedModalAction,
}