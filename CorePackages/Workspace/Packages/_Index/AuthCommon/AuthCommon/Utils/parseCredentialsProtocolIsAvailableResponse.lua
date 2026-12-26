local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local GetFFlagLuaAppSignupPasskeyAvailabilityPreflight = require(parent.SharedFlags).GetFFlagLuaAppSignupPasskeyAvailabilityPreflight

local function parseCredentialsProtocolIsAvailableResponse(data)
	local isAvailable, supportsDeviceBoundOnly
	local supportsPasskeyCreationOnDevice = true
	local isAvailable2 = false
	local v2InterfaceSupported = false

	if data.FIDO2 ~= nil then
		isAvailable = data.FIDO2.isAvailable
		supportsDeviceBoundOnly = data.FIDO2.supportsDeviceBoundOnly
		if GetFFlagLuaAppSignupPasskeyAvailabilityPreflight() then
			supportsPasskeyCreationOnDevice = data.FIDO2.supportsPasskeyCreationOnDevice ~= false
		end

		v2InterfaceSupported = true
	else
		isAvailable = data.isAvailable or false
		supportsDeviceBoundOnly = data.supportsDeviceBoundOnly or false
	end

	if data.password ~= nil then
		isAvailable2 = data.password.isAvailable
	end

	return {
		fido2Available = isAvailable,
		fido2SupportsDeviceBoundOnly = supportsDeviceBoundOnly,
		fido2SupportsPasskeyCreationOnDevice = supportsPasskeyCreationOnDevice,
		passwordsAvailable = isAvailable2,
		v2InterfaceSupported = v2InterfaceSupported,
	}
end

return parseCredentialsProtocolIsAvailableResponse