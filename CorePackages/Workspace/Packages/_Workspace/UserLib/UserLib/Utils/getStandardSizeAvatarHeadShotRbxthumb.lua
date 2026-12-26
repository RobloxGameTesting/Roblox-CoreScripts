local getRbxthumbWithTypeSizeAndOptions = require(script.Parent.getRbxthumbWithTypeSizeAndOptions)
local Constants = require(script.Parent.Constants)

local function getStandardSizeAvatarHeadShotRbxthumb(p: string, flag: boolean?)
	return getRbxthumbWithTypeSizeAndOptions(
		p,
		Constants.RbxthumbTypes.AvatarHeadShot,
		150,
		nil,
		nil,
		flag
	)
end

return getStandardSizeAvatarHeadShotRbxthumb