local Responsive = script:FindFirstAncestor("Responsive")
local parent = Responsive.Parent
local isTenFootInterface = require(parent.AppCommonLib).isTenFootInterface
local SharedFlags = require(parent.SharedFlags)
local GetFFlagApplyResolutionScale = SharedFlags.GetFFlagApplyResolutionScale

function getVirtualResolutionScale(): number?
	if not GetFFlagApplyResolutionScale() then
		return nil
	end
	if isTenFootInterface() then
		return 1.5
	end

	return 1
end

return getVirtualResolutionScale