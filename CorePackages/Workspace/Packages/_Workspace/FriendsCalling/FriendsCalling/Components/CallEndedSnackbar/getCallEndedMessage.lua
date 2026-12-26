local byName = {
	LocalHangup = "You left the call",
	RemoteHangup = "Call ended",
	Missed = "Call missed",
	Declined = "Call declined",
	Failed = "Call failed",
	Canceled = "Call canceled",
	NoReason = "Call ended",
}

local function getCallEndedMessage(input)
	return byName[input.Name]
end

return getCallEndedMessage