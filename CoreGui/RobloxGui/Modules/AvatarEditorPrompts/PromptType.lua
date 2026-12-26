local CorePackages = game:GetService("CorePackages")
local enumerate = require(CorePackages.Packages.enumerate)

local list = {
	"AllowInventoryReadAccess",
	"SaveAvatar",
	"CreateOutfit",
	"EnterOutfitName",
	"SetFavorite",
	"DeleteOutfit",
	"RenameOutfit",
	"UpdateOutfit",
	"SaveAvatarTimeout",
}

return enumerate("PromptType", list)