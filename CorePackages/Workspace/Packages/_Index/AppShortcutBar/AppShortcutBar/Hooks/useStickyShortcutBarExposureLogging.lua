local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent

local React = require(parent.React)
local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper
local logUnifyShortcutBarExposureLogged = require(AppShortcutBar.Telemetry.logUnifyShortcutBarExposureLogged)

local FFlagEnableStickyShortcutBarOnAllPlatforms = require(parent.SharedFlags).FFlagEnableStickyShortcutBarOnAllPlatforms

local FStringEnableStickyShortcutBarOnAllPlatformsIxpLayer = require(AppShortcutBar.Flags).FStringEnableStickyShortcutBarOnAllPlatformsIxpLayer
local FFlagUnifyShortcutBarExposureTelemetry = require(AppShortcutBar.Flags).FFlagUnifyShortcutBarExposureTelemetry

local flag = false

local function useStickyShortcutBarExposureLogging(flag2: boolean)
	React.useEffect(function()
		if not flag and flag2 then
			flag = true
			if FFlagUnifyShortcutBarExposureTelemetry then
				logUnifyShortcutBarExposureLogged(FFlagEnableStickyShortcutBarOnAllPlatforms)
			end
			IXPServiceWrapper:LogFlagLinkedUserLayerExposure(FStringEnableStickyShortcutBarOnAllPlatformsIxpLayer)
		end
	end, { flag2 })
end

return useStickyShortcutBarExposureLogging