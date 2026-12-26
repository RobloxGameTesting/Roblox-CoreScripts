local CoreGui = game:GetService("CoreGui")
local Modules = CoreGui.RobloxGui.Modules
local getCamMicPermissions = require(Modules.Settings.getCamMicPermissions)

local CorePackages = game:GetService("CorePackages")
local default = require(CorePackages.Workspace.Packages.PermissionsProtocol).PermissionsProtocol.default

return function(callback, kind: string?, flag: boolean?)
	local v

	if kind then
		if kind == "camera" then
			v = { default.Permissions.CAMERA_ACCESS }
		elseif kind == "microphone" then
			v = { default.Permissions.MICROPHONE_ACCESS }
		end
	end

	local function fn(p)
		callback(p.hasCameraPermissions, p.hasMicPermissions)
	end

	getCamMicPermissions(fn, v, flag, "ExperienceChat.getPermissions")
end