local FFlagAXOutfitPageRevamp = require(script.Parent.FFlagAXOutfitPageRevamp)

local avatarEditorServiceV4CreateOutfitType = game:GetEngineFeature("AvatarEditorServiceV4CreateOutfitType")

return game:DefineFastFlag("AXEnableMakeupOutfitCreation", false)
	and FFlagAXOutfitPageRevamp
	and avatarEditorServiceV4CreateOutfitType