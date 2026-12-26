local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local IsVRAppBuild = require(parent.AppCommonLib).IsVRAppBuild

local FFlagEnableQuestWebTasks = require(VrCommon.Flags.FFlagEnableQuestWebTasks)

local function isAvailable()
	return FFlagEnableQuestWebTasks and IsVRAppBuild()
end

return isAvailable