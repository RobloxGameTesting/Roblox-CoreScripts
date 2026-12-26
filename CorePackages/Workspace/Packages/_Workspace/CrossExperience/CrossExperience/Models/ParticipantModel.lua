local CrossExperience = script:FindFirstAncestor("CrossExperience")
local dependencies = require(CrossExperience.dependencies)
local SharedFlags = dependencies.SharedFlags
local FFlagEnablePartyVoiceChangersInLua = SharedFlags.FFlagEnablePartyVoiceChangersInLua

local t = dependencies.t

local ParticipantModel = {}

function ParticipantModel.new(p)
	assert(ParticipantModel.isValid(p))

	ParticipantModel.__index = ParticipantModel

	setmetatable(p, ParticipantModel)

	return p
end

function ParticipantModel.format(data)
	local participantModel = ParticipantModel.new({
		userId = data.userId,
		isLocalUser = data.isLocalUser,
		username = data.username,
		displayname = data.displayname,
		isMuted = data.isMuted,
		isMutedLocally = data.isMutedLocally,
		isVoiceChangerActive = if FFlagEnablePartyVoiceChangersInLua then data.isVoiceChangerActive else nil,
		isVoiceChangerHearMyselfActive =
			if FFlagEnablePartyVoiceChangersInLua then data.isVoiceChangerHearMyselfActive else nil,

		selectedVoicePack = if FFlagEnablePartyVoiceChangersInLua then data.selectedVoicePack else nil,
	})

	return participantModel
end

if FFlagEnablePartyVoiceChangersInLua then
	ParticipantModel.isValid = t.strictInterface({
		userId = t.number,
		isLocalUser = t.boolean,
		username = t.string,
		displayname = t.string,
		isMuted = t.boolean,
		isMutedLocally = t.boolean,
		isVoiceChangerActive = t.boolean,
		isVoiceChangerHearMyselfActive = t.boolean,
		selectedVoicePack = t.string,
	})
else
	ParticipantModel.isValid = t.strictInterface({
		userId = t.number,
		isLocalUser = t.boolean,
		username = t.string,
		displayname = t.string,
		isMuted = t.boolean,
		isMutedLocally = t.boolean,
	})
end

return ParticipantModel