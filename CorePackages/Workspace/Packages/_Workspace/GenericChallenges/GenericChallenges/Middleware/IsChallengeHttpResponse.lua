local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local constants = require(GenericChallenges.Utils.constants)

return function(forbiddenStatusCode: number, dict): boolean
	return forbiddenStatusCode == constants.forbiddenStatusCode
		and dict[constants.challengeTypeHeader] ~= nil
		and dict[constants.challengeIdHeader] ~= nil
		and dict[constants.challengeMetadataHeader] ~= nil
end