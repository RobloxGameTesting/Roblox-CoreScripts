local function isCancelConfirmed(p, p2)
	if p.startSequenceId ~= nil then
		return p2.cancelledTurnEnded
	end
	local latestDoneTurnStartSequenceId = p2.latestDoneTurnStartSequenceId
	return latestDoneTurnStartSequenceId ~= nil and latestDoneTurnStartSequenceId > (p.baselineSequenceId or -1)
end

return { isCancelConfirmed = isCancelConfirmed }