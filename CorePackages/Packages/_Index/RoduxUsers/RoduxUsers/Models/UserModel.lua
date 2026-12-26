game:DefineFastFlag("EnableHasVerifiedBadgeUserModelValidation", false)

local MockId = require(script.Parent.MockId)

local UserModel = {}

function UserModel.new(data)
	assert(UserModel.isValid(data))

	UserModel.__index = UserModel

	setmetatable(data, UserModel)

	return data
end

function UserModel.mock(options)
	options = options or {}

	local userModel = UserModel.new({
		id = options.id or MockId(),
		username = options.username or "UN_" .. tostring(math.random(100_000, 99999999)),
		displayName = options.displayName or "DN_" .. tostring(math.random(100_000, 99999999)),
		hasVerifiedBadge = options.hasVerifiedBadge or false,
		created = options.created or "",
	})

	return userModel
end

function UserModel.isValid(data): (boolean, string)
	if not data then
		return false, "Expected user information to be given"
	elseif not data.id then
		return false, "Expected user's id to be given"
	end
	if data.id ~= "0" and not data.username then
		return false, "Expected user's username to be given"
	elseif not data.displayName then
		return false, "Expected user's displayName to be given"
	end

	if game:GetFastFlag("EnableHasVerifiedBadgeUserModelValidation") and data.hasVerifiedBadge == nil then
		return false, "Expected user's hasVerifiedBadge to be given"
	end

	return true, "Valid UserModel"
end

function UserModel.isEqual(a, b): boolean
	if game:GetFastFlag("EnableHasVerifiedBadgeUserModelValidation") then
		return a.id == b.id
			and a.username == b.username
			and a.displayName == b.displayName
			and a.hasVerifiedBadge == b.hasVerifiedBadge
	end
	return a.id == b.id and a.username == b.username and a.displayName == b.displayName
end

return UserModel