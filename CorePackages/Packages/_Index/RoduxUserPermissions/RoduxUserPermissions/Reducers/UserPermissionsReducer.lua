local Package = script.Parent.Parent
local Types = Package.Types
local isPhoneVerified = require(Package.Reducers.isPhoneVerified)
local userSettings = require(Package.Reducers.userSettings)
local userSettingsMetadata = require(Package.Reducers.userSettingsMetadata)

local ReducerTypes = require(Types.ReducerTypes)

local v = {
	isPhoneVerified = false,
	userSettings = {},
	userSettingsMetadata = {},
}

return function(p)
	return function(p2, p3)
		local v2 = p2 or v
		local phoneVerified = isPhoneVerified(p)
		local fn = userSettings(p)
		local fn2 = userSettingsMetadata(p)

		return {
			isPhoneVerified = phoneVerified(v2.isPhoneVerified, p3),
			userSettings = fn(v2.userSettings, p3),
			userSettingsMetadata = fn2(v2.userSettingsMetadata, p3),
		}
	end
end