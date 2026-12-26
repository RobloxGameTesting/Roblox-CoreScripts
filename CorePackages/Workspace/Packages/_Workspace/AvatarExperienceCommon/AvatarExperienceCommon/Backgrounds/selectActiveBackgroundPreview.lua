local function selectActiveBackgroundPreview(p)
	local avatarExperience = p and p.AvatarExperience or p
	local outfitTryOn = avatarExperience and avatarExperience.AvatarScene and avatarExperience.AvatarScene.OutfitTryOn
	if not outfitTryOn then
		return nil
	end
	return outfitTryOn.BackgroundPreview
end

return selectActiveBackgroundPreview