local SocialCards = script:FindFirstAncestor("SocialCards")
local parent = SocialCards.Parent

local Foundation = require(parent.Foundation)

local IconName = Foundation.Enums.IconName

local CallCardStatus = require(script.Parent.CallCardStatus)

local function formatDuration(durationSeconds: number): string -- 1 equivalent call inferred from this helper
	if durationSeconds >= 60 then
		return `{math.floor(durationSeconds / 60)} min`
	end
	return `{durationSeconds} sec`
end

local function mapCallCard(data, callback, callback2, callback3)
	local isRinging = data.status == CallCardStatus.Ringing or data.status == CallCardStatus.Active
	local icon = if data.isInitiator then IconName.PhoneArrowDiagonalUp else IconName.PhoneArrowDiagonalDown

	local title = "Voice call"
	local description, onActivated

	if isRinging then
		description = "Ringing"
		onActivated = if data.isInitiator then nil else callback
	elseif data.status == CallCardStatus.Ongoing then
		description = "Ongoing"
		onActivated = callback3
	elseif data.status == CallCardStatus.Answered or data.status == CallCardStatus.Ended then
		description = if data.durationSeconds ~= nil then formatDuration(data.durationSeconds) else nil -- inferred equivalent call
		onActivated = callback2
	elseif data.isInitiator then
		description = "No answer"
		onActivated = callback2
	else
		title = "Missed voice call"
		description = "Tap to call back"
		onActivated = callback2
	end

	return {
		icon = icon,
		title = title,
		description = description,
		isRinging = isRinging,
		onActivated = onActivated,
	}
end

return mapCallCard