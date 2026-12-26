local RobloxAppUpdate = script:FindFirstAncestor("RobloxAppUpdate")
local parent = RobloxAppUpdate.Parent
local Promise = require(parent.Promise)

local AppUpdateServiceWrapper = {}
AppUpdateServiceWrapper.__index = AppUpdateServiceWrapper

function AppUpdateServiceWrapper.new(appUpdate)
	local self = { _appUpdate = appUpdate }

	setmetatable(self, AppUpdateServiceWrapper)
	return self
end

function AppUpdateServiceWrapper:checkForUpdate()
	return Promise.new(function(resolve, _)
		local success, result = pcall(function()
			self._appUpdate:CheckForUpdate(function(appUpdateStatus)
				resolve({ appUpdateStatus = appUpdateStatus })
			end)
		end)

		if not success then
			resolve({ errorMessage = result })
		end
	end)
end

function AppUpdateServiceWrapper:performManagedUpdate()
	self._appUpdate:PerformManagedUpdate()
end

function AppUpdateServiceWrapper:canPerformBinaryUpdate()
	return self._appUpdate:CanPerformBinaryUpdate()
end

return AppUpdateServiceWrapper