local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local ArgCheck = require(parent.ArgCheck)
local t = require(parent.t)

local FFlagEnableLuaAccountSwitch = require(parent.SharedFlags).FFlagEnableLuaAccountSwitch

local LoginResult = {}
local key = {}
LoginResult[key] = true

local interface = t.interface({
	user = t.interface({
		id = t.number,
		name = t.string,
	}),
	twoStepVerificationData = t.optional(t.interface({
		mediaType = t.string,
		ticket = t.string,
	})),

	twoStepVerificationDataV2 = t.optional(t.interface({
		mediaType = t.string,
		ticket = t.string,
	})),

	accountBlob = t.optional(t.string),
})

function LoginResult.new(data)
	local self = {
		user = {
			id = "0",
			name = "",
		},
	}

	if data and type(data) == "table" then
		if data.user then
			self.user.id = tostring(data.user.id) or self.user.id
			self.user.name = data.user.name or self.user.name
		end

		if data.twoStepVerificationData then
			self.twoStepVerificationData = {
				mediaType = data.twoStepVerificationData.mediaType or "",
				ticket = data.twoStepVerificationData.ticket or "",
			}
		end
		if FFlagEnableLuaAccountSwitch and data.accountBlob then
			self.accountBlob = data.accountBlob
		end
	end

	setmetatable(self, LoginResult)
	return self
end

function LoginResult.mock()
	local loginResult = LoginResult.new()

	loginResult.user = {
		id = "1",
		name = "ROBLOX",
	}

	loginResult.twoStepVerificationData = {
		mediaType = "Email",
		ticket = "00000000-0000-0000-0000-000000000000",
	}

	return loginResult
end

function LoginResult:fromJsonData()
	local loginResult = LoginResult.new()

	local success, err = interface(self)

	if success then
		loginResult.user = {
			id = tostring(self.user.id),
			name = self.user.name,
		}

		if self.twoStepVerificationData then
			loginResult.twoStepVerificationData = {
				mediaType = self.twoStepVerificationData.mediaType,
				ticket = self.twoStepVerificationData.ticket,
			}
		end

		if FFlagEnableLuaAccountSwitch and self.accountBlob then
			loginResult.accountBlob = self.accountBlob
		end
	else
		ArgCheck.assert(false, err)
	end

	return loginResult
end

function LoginResult.is(value): boolean
	if type(value) ~= "table" then
		return false
	end

	return value[key] == true
end

function LoginResult:hasTwoStepData()
	return LoginResult.is(self) and type(self.twoStepVerificationData) == "table"
end

LoginResult.__index = LoginResult

return LoginResult