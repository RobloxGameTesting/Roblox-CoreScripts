local CoreGui = game:GetService("CoreGui")
local Modules = CoreGui.RobloxGui.Modules
local selfViewVisibilityUpdatedSignal = require(Modules.SelfView.selfViewVisibilityUpdatedSignal)

local selfViewIsOpenAndVisible = false
local PublicApi = {}

function PublicApi.getSelfViewIsOpenAndVisible()
	return selfViewIsOpenAndVisible
end

function PublicApi.setSelfViewIsOpenAndVisible(selfViewIsOpenAndVisible2)
	selfViewIsOpenAndVisible = selfViewIsOpenAndVisible2
	selfViewVisibilityUpdatedSignal:fire()
end

return PublicApi