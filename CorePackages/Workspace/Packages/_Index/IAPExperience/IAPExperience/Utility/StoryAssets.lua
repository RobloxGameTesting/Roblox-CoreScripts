local parent = script.Parent.Parent.Parent
local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local iconsgraphicpremium_xlarge = Images["icons/graphic/premium_xlarge"]
local iconscontrolskeysxboxA = Images["icons/controls/keys/xboxA"]
local iconscontrolskeysxboxB = Images["icons/controls/keys/xboxB"]
return {
	ICONS = {
		PREMIUM_ICON_LARGE = iconsgraphicpremium_xlarge,
		A_ICON = iconscontrolskeysxboxA,
		B_ICON = iconscontrolskeysxboxB,
	},
}