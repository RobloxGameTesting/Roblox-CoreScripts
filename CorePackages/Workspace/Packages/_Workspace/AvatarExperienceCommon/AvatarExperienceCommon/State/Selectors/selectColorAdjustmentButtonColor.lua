local selectAvatarPreviewColors = require(script.Parent.selectAvatarPreviewColors)

local function selectColorAdjustmentButtonColor(p)
	local avatarPreviewColors = selectAvatarPreviewColors(p)
	if avatarPreviewColors then
		local headColor3 = avatarPreviewColors.headColor3
		local torsoColor3 = avatarPreviewColors.torsoColor3
		return headColor3 or torsoColor3 or Color3.new()
	end
	return Color3.new()
end

return selectColorAdjustmentButtonColor