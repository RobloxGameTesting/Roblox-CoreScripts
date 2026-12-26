local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local Modules = CoreGui.RobloxGui.Modules
local IXPServiceWrapper = require(CorePackages.Workspace.Packages.IxpServiceWrapper).IXPServiceWrapper

local GetFStringInExperienceNotificationsLayer = require(Modules.Flags.GetFStringInExperienceNotificationsLayer)

local GetFFlagEnableNewInviteMenuIXP = require(Modules.Flags.GetFFlagEnableNewInviteMenuIXP)
local GetFFlagInviteListRerank = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagInviteListRerank

local NewInviteMenuExperimentManager = {}
NewInviteMenuExperimentManager.__index = NewInviteMenuExperimentManager

function NewInviteMenuExperimentManager.new(ixpServiceWrapper)
	local self = {
		_ixpServiceWrapper = ixpServiceWrapper or IXPServiceWrapper,
		_styleEnabled = false,
		_customizationEnabled = false,
		_newSendEndpointEnabled = false,
		_inviteListSortOrder = if GetFFlagInviteListRerank() then 0 else nil,
	}
	setmetatable(self, NewInviteMenuExperimentManager)
	return self
end

function NewInviteMenuExperimentManager:getStyleEnabled()
	return self._styleEnabled
end

function NewInviteMenuExperimentManager:getCustomizationEnabled()
	return self._customizationEnabled
end

function NewInviteMenuExperimentManager:getNewSendEndpointEnabled()
	return self._newSendEndpointEnabled
end

if GetFFlagInviteListRerank() then
	function NewInviteMenuExperimentManager:getInviteListSortOrder()
		return self._inviteListSortOrder
	end
end

function NewInviteMenuExperimentManager:initialize()
	if not GetFFlagEnableNewInviteMenuIXP() then
		return
	end

	task.spawn(function()
		self._ixpServiceWrapper:WaitForInitialization()
		local layerData = self._ixpServiceWrapper:GetLayerData(GetFStringInExperienceNotificationsLayer())
		if layerData then
			self._styleEnabled = layerData.NewInviteMenuStyleEnabled or false
			self._customizationEnabled = layerData.NewInviteMenuCustomizationEnabled or false
			self._newSendEndpointEnabled = layerData.NewInviteMenuEndpointEnabled or false
			if GetFFlagInviteListRerank() then
				self._inviteListSortOrder = layerData.invite_list_sort_order or 0
			else
				self._inviteListSortOrder = nil
			end
		end
	end)
end

NewInviteMenuExperimentManager.default = NewInviteMenuExperimentManager.new()
return NewInviteMenuExperimentManager