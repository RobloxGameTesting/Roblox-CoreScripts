local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local Dash = require(parent.Dash)
local join = Dash.join

local selectHasBodyTryOn = require(script.Parent.selectHasBodyTryOn)
local selectDefaultTryOnBodyColors = require(script.Parent.selectDefaultTryOnBodyColors)

local function selectAvatarPreviewColors(p)
	local outfitTryOn = p.AvatarExperience.AvatarScene.OutfitTryOn
	local avatarEditor = p.AvatarExperience.AvatarEditor
	local hasBodyTryOn = selectHasBodyTryOn(p)
	local bodyColor3s = avatarEditor.Character.BodyColor3s
	local v
	if outfitTryOn.DefaultTryOnBodyColorsToggled then
		v = selectDefaultTryOnBodyColors(p)
	else
		v = outfitTryOn.BodyColor3s
	end

	if hasBodyTryOn and bodyColor3s and v then
		return (join(bodyColor3s, v))
	end
	return bodyColor3s
end

return selectAvatarPreviewColors