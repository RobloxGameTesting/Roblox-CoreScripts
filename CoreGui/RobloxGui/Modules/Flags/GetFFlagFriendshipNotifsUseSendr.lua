local CorePackages = game:GetService("CorePackages")
local IXPServiceWrapper = require(CorePackages.Workspace.Packages.IxpServiceWrapper).IXPServiceWrapper
local defineFastFlag = game:DefineFastFlag("FriendshipNotifsUseSendrEnabledForAll", false)
local defineFastFlag2 = game:DefineFastFlag("FriendshipNotifsUseSendrExperiment_v2", false)
local defineFastString = game:DefineFastString("FriendshipNotifsUseSendrLayerName", "Notification.Toast")
local defineFastString2 = game:DefineFastString("FriendshipNotifsUseSendrLayerValue", "EnableNotificationViaSENDR")

local flag = false
local success
local result

return function()
	if defineFastFlag2 and not flag then
		success, result = pcall(function()
			flag = true
			return IXPServiceWrapper:GetLayerData(defineFastString)
		end)
	end

	return defineFastFlag or success and result and result[defineFastString2]
end