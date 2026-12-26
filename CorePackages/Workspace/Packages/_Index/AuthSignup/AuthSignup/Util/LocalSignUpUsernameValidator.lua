local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent
local AuthCommon = require(parent.AuthCommon)
local ArgCheck = require(parent.ArgCheck)
local UsernameIssue = AuthCommon.Enums.UsernameIssue

local LocalSignUpUsernameValidator = {}

function LocalSignUpUsernameValidator.isLengthTooShortOrTooLong(text): boolean
	ArgCheck.isType(text, "string", "username passed into isLengthTooShortOrTooLong")

	local result = string.len(text)
	return result < 3 or result > 20
end

function LocalSignUpUsernameValidator.hasBoundingUnderscore(text): boolean
	ArgCheck.isType(text, "string", "username passed into hasBoundingUnderscore")

	return string.sub(text, 1, 1) == "_" or string.sub(text, -1) == "_"
end

function LocalSignUpUsernameValidator.hasMultipleUnderscores(text): boolean
	ArgCheck.isType(text, "string", "username passed into hasMultipleUnderscores")

	local _, count = string.gsub(text, "_", "")
	return count > 1
end

function LocalSignUpUsernameValidator.containsInvalidCharacter(text): boolean
	ArgCheck.isType(text, "string", "username passed into containsInvalidCharacter")

	return string.match(text, "[^_%w]") ~= nil
end

function LocalSignUpUsernameValidator.locallyValidateUsername(data, p)
	ArgCheck.isType(p, "string", "username passed into locallyValidateUsername")

	local dict = {}

	dict[UsernameIssue.LengthTooShortOrTooLong] = data.isLengthTooShortOrTooLong(p)
	dict[UsernameIssue.BoundingUnderscore] = data.hasBoundingUnderscore(p)
	dict[UsernameIssue.MultipleUnderscores] = data.hasMultipleUnderscores(p)
	dict[UsernameIssue.ContainsInvalidCharacter] = data.containsInvalidCharacter(p)

	return dict
end

return LocalSignUpUsernameValidator