local AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")

local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local React = require(parent.React)

local EdpVideoBlockingConfig = require(script.Parent.EdpVideoBlockingConfig)
local VideoPlaybackCoordinator = require(script.Parent.VideoPlaybackCoordinator)
local useCanDevicePlayVideoPreview = require(script.Parent.useCanDevicePlayVideoPreview)

local enableManufacturerDeny = EdpVideoBlockingConfig.enableManufacturerDeny == true
	or EdpVideoBlockingConfig.enableDeviceDeny == true
	or EdpVideoBlockingConfig.enableMaxMemoryDeny == true
	or EdpVideoBlockingConfig.enableAvailableRamDeny == true

local function useExclusiveVideoPlayback(flag: boolean, p: string, flag2: boolean, p2: string?)
	local canDevicePlayVideoPreview = useCanDevicePlayVideoPreview(EdpVideoBlockingConfig, "", p)

	local result = React.useMemo(function(): boolean
		if not enableManufacturerDeny or not flag2 or not flag then
			return false
		end
		return not canDevicePlayVideoPreview()
	end, { flag2, flag, canDevicePlayVideoPreview })

	local state, setState = React.useState(true)
	React.useEffect(function()
		local onHideConnection = AppLifecycleObserverService.OnHide:Connect(function()
			setState(false)
		end)
		local onUnhideConnection = AppLifecycleObserverService.OnUnhide:Connect(function()
			setState(true)
		end)

		return function()
			onHideConnection:Disconnect()
			onUnhideConnection:Disconnect()
		end
	end, {})

	local state2, setState2 = React.useState(nil)
	local v = flag and not result
	React.useEffect(function()
		if v then
			setState2(function(p: string?)
				return if p == p2 then p else nil
			end)
		else
			setState2(nil)
		end
	end, { v, p2 })

	local callback = React.useCallback(function()
		setState2(p2)
	end, { p2 })

	local v2 = v and state2 ~= p2
	local state3, setState3 = React.useState(false)

	React.useEffect(function()
		if not v2 then
			setState3(false)
			return nil
		end

		return VideoPlaybackCoordinator.acquireExclusivePlayback("ExclusiveVideoPlayback", setState3)
	end, { v2 })

	return v2 and state3 and state, callback
end

return useExclusiveVideoPlayback