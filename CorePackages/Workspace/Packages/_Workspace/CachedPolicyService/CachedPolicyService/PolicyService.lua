local Players = game:GetService("Players")

local isSubjectToChinaPolicies = true
local isContentSharingAllowed = false
local policyInfo
local done = false
local flag = false

local bindableEvent = Instance.new("BindableEvent")

local PolicyService = {}

function PolicyService:InitAsync()
	if _G.__TESTEZ_RUNNING_TEST__ then
		isSubjectToChinaPolicies = false
		isContentSharingAllowed = true

		return
	end

	if done then
		return
	end
	if flag then
		bindableEvent.Event:Wait()
		return
	end
	flag = true

	local localPlayer = Players.LocalPlayer
	while not localPlayer do
		Players.PlayerAdded:Wait()
		localPlayer = Players.LocalPlayer
	end
	assert(localPlayer, "")

	pcall(function()
		policyInfo = game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(localPlayer)
	end)
	if policyInfo then
		isSubjectToChinaPolicies = policyInfo.IsSubjectToChinaPolicies
		isContentSharingAllowed = policyInfo.IsContentSharingAllowed
	end

	done = true
	bindableEvent:Fire()
end

function PolicyService:IsSubjectToChinaPolicies()
	self:InitAsync()

	return isSubjectToChinaPolicies
end

function PolicyService:IsContentSharingAllowed()
	self:InitAsync()

	return isContentSharingAllowed
end

return PolicyService