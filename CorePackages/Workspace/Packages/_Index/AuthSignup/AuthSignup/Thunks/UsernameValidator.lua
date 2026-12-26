local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent
local AuthCommon = require(parent.AuthCommon)

local Cryo = require(parent.Cryo)
local ArgCheck = require(parent.ArgCheck)
local Promise = require(parent.Promise)

local UsernameIssue = AuthCommon.Enums.UsernameIssue
local IssueCondition = AuthCommon.Enums.IssueCondition
local PostUsernameValid = AuthCommon.Http.Requests.PostUsernameValid
local SharedFlags = require(parent.SharedFlags)

local LocalSignUpUsernameValidator = require(AuthSignup.Util.LocalSignUpUsernameValidator)

local FFlagAllowCurrentUsernameOnSignup = SharedFlags.FFlagAllowCurrentUsernameOnSignup
local GetFFlagFixUsernameValidationAlreadyInUse = SharedFlags.GetFFlagFixUsernameValidationAlreadyInUse
local GetFFlagFixUsernameValidationBackendCriteria = SharedFlags.GetFFlagFixUsernameValidationBackendCriteria

local byCode = {
	[0] = UsernameIssue.None,
	[1] = UsernameIssue.AlreadyInUse,
	[2] = UsernameIssue.Inappropriate,
	[3] = UsernameIssue.LengthTooShortOrTooLong,
	[4] = UsernameIssue.BoundingUnderscore,
	[5] = UsernameIssue.MultipleUnderscores,
	[6] = UsernameIssue.ContainsSpaces,
	[7] = UsernameIssue.ContainsInvalidCharacter,
	[10] = UsernameIssue.ContainsPII,
}

local issueMessageList = {
	[UsernameIssue.ContainsInvalidCharacter] = "Authentication.SignUp.Label.UsernameError1",
	[UsernameIssue.LengthTooShortOrTooLong] = "Authentication.SignUp.Label.UsernameError2",
	[UsernameIssue.AlreadyInUse] = "Authentication.SignUp.Label.UsernameError3",
	[UsernameIssue.Inappropriate] = "Authentication.SignUp.Label.UsernameError4",
	[UsernameIssue.BoundingUnderscore] = "Authentication.SignUp.Label.UsernameError5",
	[UsernameIssue.MultipleUnderscores] = "Authentication.SignUp.Label.UsernameError6",
	[UsernameIssue.ContainsPII] = "Authentication.SignUp.Label.UsernameError7",
}

local function getIssueMessageList()
	return issueMessageList
end

local function getDefaultIssues()
	local defaultIssues = {}

	for k in pairs(issueMessageList) do
		if
			k == UsernameIssue.ContainsInvalidCharacter
			or k == UsernameIssue.LengthTooShortOrTooLong
			or k == UsernameIssue.AlreadyInUse
		then
			defaultIssues[k] = IssueCondition.Problematic
		else
			defaultIssues[k] = IssueCondition.Hidden
		end
	end

	return defaultIssues
end

local function resetNonHiddenIssuesToProblematic(items)
	local joined = Cryo.Dictionary.join(items)

	for k, v in pairs(joined) do
		if v ~= IssueCondition.Hidden then
			joined[k] = IssueCondition.Problematic
		end
	end

	return joined
end

local function validateFunction(p, input, birthday, items, context) -- 1 equivalent call inferred from this helper
	return function(_)
		ArgCheck.isType(input, "string", "username passed into UsernameValidator.validateFunction")
		ArgCheck.isType(birthday, "string", "birthday passed into UsernameValidator.validateFunction")
		ArgCheck.isType(items, "table", "previousIssues passed into UsernameValidator.validateFunction")

		if input == "" then
			return Promise.resolve({
				Input = input,
				InputValid = false,
				IssueCondition = resetNonHiddenIssuesToProblematic(items),
			})
		end

		local joined = Cryo.Dictionary.join(items)

		local locallyValidateUsername = LocalSignUpUsernameValidator:locallyValidateUsername(input)
		local found = false
		for _, v in pairs(locallyValidateUsername) do
			if v then
				found = true
				break
			end
		end

		if found then
			for k, item in pairs(items) do
				local entry = locallyValidateUsername[k]

				if item == IssueCondition.Hidden and entry then
					joined[k] = IssueCondition.Problematic
				elseif item ~= IssueCondition.Hidden then
					if GetFFlagFixUsernameValidationBackendCriteria() and entry == nil then
						joined[k] = IssueCondition.Hidden
					elseif not GetFFlagFixUsernameValidationAlreadyInUse() or entry ~= nil then
						joined[k] = entry == false and IssueCondition.Resolved or IssueCondition.Problematic
					end
				end
			end

			return Promise.resolve({
				Input = input,
				InputValid = false,
				IssueCondition = joined,
			})
		end

		for k, v in pairs(joined) do
			joined[k] = v == IssueCondition.Hidden and IssueCondition.Hidden or IssueCondition.Resolved
		end

		return PostUsernameValid(p, input, birthday, context):andThen(function(p)
			local code = p and p.responseBody and p.responseBody.code
			local entry = byCode[code]

			if entry then
				if entry == UsernameIssue.ContainsSpaces then
					joined[UsernameIssue.ContainsInvalidCharacter] = IssueCondition.Problematic
				elseif entry ~= UsernameIssue.None then
					joined[entry] = IssueCondition.Problematic
				end
			else
				warn("UsernameValidator.validateFunction() Received unrecognized response code: ", code)
			end

			return Promise.resolve({
				Input = input,
				InputValid = entry == UsernameIssue.None,
				IssueCondition = joined,
			})
		end, function(_)
			return Promise.resolve({
				Input = input,
				InputValid = true,
				IssueCondition = joined,
			})
		end)
	end
end

local function isKeptCurrentUsername(text, currentUsername): boolean -- 1 equivalent call inferred from this helper
	return currentUsername ~= nil and currentUsername ~= "" and string.lower(text) == string.lower(currentUsername)
end

local function resolveAlreadyInUseIfKeptCurrentUsername(p)
	if p.IssueCondition[UsernameIssue.AlreadyInUse] ~= IssueCondition.Problematic then
		return p
	end

	local joined = Cryo.Dictionary.join(p.IssueCondition)
	joined[UsernameIssue.AlreadyInUse] = IssueCondition.Resolved

	local inputValid = true
	for _, v in pairs(joined) do
		if v == IssueCondition.Problematic then
			inputValid = false
			break
		end
	end

	return Cryo.Dictionary.join(p, {
		InputValid = inputValid,
		IssueCondition = joined,
	})
end

local function validateFunctionRefactor(p, p2, items, options)
	options = options or {}

	local birthday = options.birthday
	local context = options.context
	local fn = validateFunction(p, p2, birthday, items, context) -- inferred equivalent call

	if FFlagAllowCurrentUsernameOnSignup and isKeptCurrentUsername(p2, options.currentUsername) then -- inferred equivalent call
		return function(p)
			return fn(p):andThen(resolveAlreadyInUseIfKeptCurrentUsername)
		end
	end

	return fn
end

return {
	validateFunction = validateFunctionRefactor,
	getIssueMessageList = getIssueMessageList,
	getDefaultIssues = getDefaultIssues,
}