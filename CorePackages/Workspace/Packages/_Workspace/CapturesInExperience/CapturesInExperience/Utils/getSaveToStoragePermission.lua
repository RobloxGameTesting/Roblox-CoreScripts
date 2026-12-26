local Package = script.Parent.Parent
local parent = Package.Parent

local UserInputService = game:GetService("UserInputService")

local default = require(parent.PermissionsProtocol).PermissionsProtocol.default

local SaveCaptureToExternalStorage = require(Package.Thunks.SaveCaptureToExternalStorage)
local SaveCapturesToExternalStorage = require(Package.Thunks.SaveCapturesToExternalStorage)

local Types = require(Package.Types)

return function(list, callback, callback2)
	default:hasPermissions({ default.Permissions.WRITE_MEDIA_STORAGE }):andThen(function(p)
		local flag = p.status == default.Status.AUTHORIZED or UserInputService:GetPlatform() == Enum.Platform.OSX
		if UserInputService:GetPlatform() == Enum.Platform.Android and not flag then
			if not callback then
				return
			end
			assert(callback ~= nil, "openPermissionModal is not nil")
			callback()
		elseif not flag then
			default:requestPermissions({ default.Permissions.WRITE_MEDIA_STORAGE }):andThen(function(p)
				local flag = p.status == default.Status.AUTHORIZED or p.status == default.Status.UNSUPPORTED

				if flag then
					if #list > 0 then
						callback2(SaveCapturesToExternalStorage(list))
					else
						callback2(SaveCaptureToExternalStorage(list))
					end
				end
			end)
				:catch(function() end)
		elseif #list > 0 then
			callback2(SaveCapturesToExternalStorage(list))
		else
			callback2(SaveCaptureToExternalStorage(list))
		end
	end)
		:catch(function()
			if UserInputService:GetPlatform() ~= Enum.Platform.Android then
				return
			end

			if not callback then
				return
			end
			assert(callback ~= nil, "openPermissionModal is not nil")
			callback()
		end)

	return nil
end