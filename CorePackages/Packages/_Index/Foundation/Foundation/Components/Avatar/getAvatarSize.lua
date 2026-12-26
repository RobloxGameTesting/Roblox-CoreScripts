local Foundation = script:FindFirstAncestor("Foundation")

local AvatarSize = require(Foundation.Enums.AvatarSize)

local Tokens = require(Foundation.Providers.Style.Tokens)

local function getAvatarSize(p, key, flag: boolean)
	if flag then
		local size_s = {
			[AvatarSize.XSmall] = p.Size.Size_300,
			[AvatarSize.Small] = p.Size.Size_400,
			[AvatarSize.Medium] = p.Size.Size_500,
			[AvatarSize.Large] = p.Size.Size_600,
			[AvatarSize.XLarge] = p.Size.Size_600,
		}
		return size_s[key]
	end
	local size_s = {
		[AvatarSize.XSmall] = p.Size.Size_600,
		[AvatarSize.Small] = p.Size.Size_800,
		[AvatarSize.Medium] = p.Size.Size_1000,
		[AvatarSize.Large] = p.Size.Size_1200,
		[AvatarSize.XLarge] = p.Size.Size_1400,
		[AvatarSize.Pictogram] = p.Size.Size_2400,
	}
	return size_s[key]
end

return getAvatarSize