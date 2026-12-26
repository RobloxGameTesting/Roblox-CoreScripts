local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent
local AuthCommon = require(parent.AuthCommon)
local ArgCheck = require(parent.ArgCheck)

local UsernameIssue = AuthCommon.Enums.UsernameIssue

local LocalSignUpDisplayNameValidator = {}

function LocalSignUpDisplayNameValidator.isLengthTooShortOrTooLong(text): boolean
	ArgCheck.isType(text, "string", "displayName passed into isLengthTooShortOrTooLong")

	local result = string.len(text)
	return result < 3 or result > 20
end

function LocalSignUpDisplayNameValidator.hasBoundingUnderscore(text): boolean
	ArgCheck.isType(text, "string", "displayName passed into hasBoundingUnderscore")

	return string.sub(text, 1, 1) == "_" or string.sub(text, -1) == "_"
end

function LocalSignUpDisplayNameValidator.hasMultipleUnderscores(text): boolean
	ArgCheck.isType(text, "string", "displayName passed into hasMultipleUnderscores")

	local _, count = string.gsub(text, "_", "")
	return count > 1
end

function LocalSignUpDisplayNameValidator.containsInvalidCharacter(character): boolean
	ArgCheck.isType(character, "string", "displayName passed into containsInvalidCharacter")
	return utf8.len(character) == nil
end

function LocalSignUpDisplayNameValidator.locallyValidateDisplayName(data, p)
	ArgCheck.isType(p, "string", "username passed into locallyValidateDisplayName")

	local dict = {}

	dict[UsernameIssue.LengthTooShortOrTooLong] = data.isLengthTooShortOrTooLong(p)
	dict[UsernameIssue.BoundingUnderscore] = data.hasBoundingUnderscore(p)
	dict[UsernameIssue.MultipleUnderscores] = data.hasMultipleUnderscores(p)
	dict[UsernameIssue.ContainsInvalidCharacter] = data.containsInvalidCharacter(p)

	return dict
end

return LocalSignUpDisplayNameValidator