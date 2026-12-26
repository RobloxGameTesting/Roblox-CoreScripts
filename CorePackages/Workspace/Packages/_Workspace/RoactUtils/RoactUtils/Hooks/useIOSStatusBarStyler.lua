local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local NotificationType = require(parent.RobloxAppEnums).NotificationType

local React = require(parent.React)

local _ = {
	LIGHT = "lightcontent",
	DEFAULT = "default",
}

local function fn(style: string)
	local platform = UserInputService:GetPlatform()
	if platform == Enum.Platform.IOS then
		GuiService:BroadcastNotification(
			HttpService:JSONEncode({ style = style }),
			NotificationType.SET_STATUS_BAR_STYLE
		)
	end
end

local function useIOSStatusBarStyler(flag: boolean, callback)
	local fn2 = callback or fn
	React.useEffect(function()
		local text = flag and "lightcontent" or "default"
		fn2(text)
		return function()
			fn2("default")
		end
	end, { flag })
end

return useIOSStatusBarStyler