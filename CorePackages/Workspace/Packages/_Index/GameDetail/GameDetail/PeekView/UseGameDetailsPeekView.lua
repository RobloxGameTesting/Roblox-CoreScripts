local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent
local isSubjectToDesktopPolicies = require(parent.SharedFlags).isSubjectToDesktopPolicies
local Players = game:GetService("Players")

return function(): boolean
	if not Players.LocalPlayer then
		return false
	end

	if isSubjectToDesktopPolicies() then
		return false
	end

	return true
end