local MomentScenes = script:FindFirstAncestor("MomentScenes")
local parent = MomentScenes.Parent
local SafeFlags = require(parent.SafeFlags)

return {
	MomentScenesAvatarMomentUserId = SafeFlags.createGetFFlag("MomentScenesAvatarMomentUserId")(),
	MomentScenesAvatarMomentDefaultClothing = SafeFlags.createGetFFlag("MomentScenesAvatarMomentDefaultClothing")(),
}