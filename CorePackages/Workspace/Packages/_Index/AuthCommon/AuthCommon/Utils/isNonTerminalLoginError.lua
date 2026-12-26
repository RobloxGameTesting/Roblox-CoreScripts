local AuthCommon = script:FindFirstAncestor("AuthCommon")

local LoginErrorCodes = require(AuthCommon.Enums.LoginErrorCodes)

local function isNonTerminalLoginError(data, options): boolean
	if typeof(data) ~= "table" then
		return false
	end

	local options2 = options or {}
	local errorCode = data.errorCode

	if errorCode == LoginErrorCodes.Captcha then
		return true
	elseif errorCode == LoginErrorCodes.SecurityQuestions then
		return options2.securityQuestionsEnabled ~= false
			and data.securityQuestionsData ~= nil
			and data.securityQuestionsCallback ~= nil
	elseif errorCode == LoginErrorCodes.MultipleUsersPerCredential then
		if options2.accountSelectorEnabled == false or data.usersData == nil then
			return false
		end
		if options2.accountSelectorRequiresCredentials then
			return options2.credentialValue ~= nil and options2.password ~= nil
		end
		return true
	elseif
		errorCode == LoginErrorCodes.EmptyAccountSwitchBlobRequired
		or errorCode == LoginErrorCodes.ParentEmptyAccountSwitchBlobRequired
	then
		return options2.accountSwitchEnabled == true
	end

	return false
end

return isNonTerminalLoginError