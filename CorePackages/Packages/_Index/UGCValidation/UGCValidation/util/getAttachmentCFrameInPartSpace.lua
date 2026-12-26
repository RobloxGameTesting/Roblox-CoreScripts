local parent = script.Parent.Parent
local R15plusUtils = require(parent.util.R15plusUtils)

return function(instance)
	if not R15plusUtils.checkFlagEnabledForAllowHrd() then
		return instance.CFrame
	end
	local cframe = instance.CFrame
	local parent = instance.Parent
	while parent and parent:IsA("Attachment") do
		cframe = parent.CFrame * cframe
		parent = parent.Parent
	end
	return cframe
end