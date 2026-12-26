local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent
local AuthCommon = require(parent.AuthCommon)

local PostPasswordValid = AuthCommon.Http.Requests.PostPasswordValid
local Promise = require(parent.Promise)
local PasswordIssue = AuthCommon.Enums.PasswordIssue
local IssueCondition = AuthCommon.Enums.IssueCondition

local SharedFlags = require(parent.SharedFlags)
local FFlagSignUpPasswordCopyV2 = SharedFlags.FFlagSignUpPasswordCopyV2
local GetFFlagPasswordErrorLength = SharedFlags.GetFFlagPasswordErrorLength
local issueMessageList

if FFlagSignUpPasswordCopyV2 then
	issueMessageList = {
		[PasswordIssue.Length] = "Authentication.SignUp.Label.PasswordPlaceholder",
		[PasswordIssue.UsernameMatch] = "Authentication.SignUp.Label.PasswordError2.V2",
		[PasswordIssue.Simple] = "Authentication.SignUp.Label.PasswordError3.V2",
	}
else
	issueMessageList = {
		[PasswordIssue.Length] = GetFFlagPasswordErrorLength() and "Authentication.SignUp.PasswordErrorLength"
			or "Authentication.SignUp.Label.PasswordError1",

		[PasswordIssue.UsernameMatch] = "Authentication.SignUp.Label.PasswordError2",
		[PasswordIssue.Simple] = "Authentication.SignUp.Label.PasswordError3",
	}
end
local function getIssueMessageList()
	return issueMessageList
end

local function getDefaultIssues()
	local problematics = {}

	for k in pairs(issueMessageList) do
		problematics[k] = IssueCondition.Problematic
	end

	return problematics
end

local function validateFunction(p, username, input, bySimple) -- 1 equivalent call inferred from this helper
	return function(_)
		local issueCondition = {}
		issueCondition[PasswordIssue.Length] = IssueCondition.Resolved
		issueCondition[PasswordIssue.UsernameMatch] = IssueCondition.Resolved
		issueCondition[PasswordIssue.Simple] = bySimple[PasswordIssue.Simple] ~= IssueCondition.Hidden
			and IssueCondition.Resolved
			or IssueCondition.Hidden

		if username == nil or input == nil or username == "" or input == "" or string.match(input, "%S") == nil then
			for k in pairs(issueCondition) do
				if issueCondition[k] == IssueCondition.Resolved then
					issueCondition[k] = IssueCondition.Problematic
				end
			end

			return Promise.resolve({
				Input = input,
				InputValid = false,
				IssueCondition = issueCondition,
			})
		end

		return PostPasswordValid(p, username, input):andThen(function(p)
			local v = {}

			local code = p and p.responseBody and p.responseBody.code
			if type(code) == "number" then
				if code == 2 then
					issueCondition[PasswordIssue.Length] = IssueCondition.Problematic
				elseif code == 3 then
					issueCondition[PasswordIssue.UsernameMatch] = IssueCondition.Problematic
				elseif code == 4 or code == 5 then
					issueCondition[PasswordIssue.Simple] = IssueCondition.Problematic
				end
			else
				warn("JSON failure")
			end

			v.Input = input
			v.InputValid = code == 0
			v.IssueCondition = issueCondition

			return Promise.resolve(v)
		end, function(_)
			return Promise.resolve({
				Input = input,
				InputValid = true,
				IssueCondition = issueCondition,
			})
		end)
	end
end

local function validateFunctionRefactor(p, input, p2, options)
	options = options or {}

	return validateFunction(p, options.username, input, p2) -- inferred equivalent call
end

return {
	validateFunction = validateFunctionRefactor,
	getIssueMessageList = getIssueMessageList,
	getDefaultIssues = getDefaultIssues,
}