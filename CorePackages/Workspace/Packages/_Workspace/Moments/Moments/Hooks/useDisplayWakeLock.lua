local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local getDeviceDisplayService = require(Moments.Utils.getDeviceDisplayService)
local isDisplayWakeLockSupported = require(Moments.Utils.isDisplayWakeLockSupported)

local function useDisplayWakeLock(flag: boolean)
	React.useEffect(function()
		if not flag or not isDisplayWakeLockSupported() then
			return
		end

		local deviceDisplayService = getDeviceDisplayService()
		local wakeLock = deviceDisplayService:AcquireWakeLock("Moments.WatchFeed")
		return function()
			wakeLock:Destroy()
		end
	end, { flag })
end

return useDisplayWakeLock