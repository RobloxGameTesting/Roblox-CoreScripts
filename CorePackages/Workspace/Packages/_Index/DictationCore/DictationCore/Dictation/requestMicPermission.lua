local DictationCore = script:FindFirstAncestor("DictationCore")
local parent = DictationCore.Parent

local default = require(parent.PermissionsProtocol).PermissionsProtocol.default

local permissionStatus = {
	Granted = "granted",
	Denied = "denied",
	AlreadyAllowed = "already_allowed",
}

local function requestMicPermission()
	return default:hasPermissions({ default.Permissions.MICROPHONE_ACCESS }):andThen(function(p)
		if p.status == default.Status.AUTHORIZED then
			return { status = permissionStatus.AlreadyAllowed }
		end
		return default:requestPermissions({ default.Permissions.MICROPHONE_ACCESS }):andThen(function(p)
			if p.status == default.Status.AUTHORIZED then
				return { status = permissionStatus.Granted }
			end
			return { status = permissionStatus.Denied }
		end)
	end)
		:catch(function(err)
			return { status = permissionStatus.Denied, error = tostring(err) }
		end)
end

return {
	requestMicPermission = requestMicPermission,
	PermissionStatus = permissionStatus,
}