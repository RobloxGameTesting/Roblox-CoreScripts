local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local constants = require(GenericChallenges.Utils.constants)
local GenericType = require(GenericChallenges.Types.GenericType)
local parent = GenericChallenges.Parent

local base64 = require(parent.AuthCommon).Utils.Base64

local HttpService = game:GetService("HttpService")

local ChallengeHeaders = {}
ChallengeHeaders.__index = ChallengeHeaders

function ChallengeHeaders.new(dict)
	local self = {}
	self.challengeId = dict[constants.challengeIdHeader]
	local decoded = base64.Decode(dict[constants.challengeMetadataHeader])
	self.challengeMetadata = {
		raw = dict[constants.challengeMetadataHeader],
		decoded = decoded,
		typed = HttpService:JSONDecode(decoded),
	}
	self.challengeType = {
		raw = dict[constants.challengeTypeHeader],
		typed = GenericType.fromRawValue(dict[constants.challengeTypeHeader]),
	}
	return setmetatable(self, ChallengeHeaders)
end

return ChallengeHeaders