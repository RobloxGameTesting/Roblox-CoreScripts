local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local avatarScreen = require(parent.AvatarExperienceNavigation).Enums.AvatarScreen

local function resolve(p)
	if not p.getParam then
		return nil, nil
	end

	local param = p.getParam("entryOrigin")
	if param and param.screenName then
		return param.screenName, param.screenParams
	end

	return p.getParam("prevNavPage"), nil
end

local function park(p, avatarExperienceLandingPage: string?)
	if p.navigate == nil then
		return
	end
	p.navigate(
		if avatarExperienceLandingPage == avatarScreen.AvatarExperienceLandingPage then avatarScreen.AvatarExperienceLandingPage else avatarScreen.Catalog
	)
end

return {
	resolve = resolve,
	park = park,
}