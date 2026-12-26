local dict = {
	[10] = "Feature.Avatar.Message.LookApiInvalidOwnership",
	[14] = "Feature.Avatar.Message.LookApiInvalidOutfit",
	[15] = "Feature.Avatar.Message.LookApiAvatarHashModerated",
	[33] = "Feature.Avatar.Message.LookApiUnownedEmote",
	[34] = "Feature.Avatar.Message.LookApiUnownedBackground",
	[35] = "Feature.Avatar.Message.LookApiPlusIneligibleBackground",
	[36] = "Feature.Avatar.Message.LookApiItemNotPubliclyVisible",
	[37] = "Feature.Avatar.Message.LookApiInvalidEmoteOrBackground",
}

local function getAvatarLookPublishErrorMessageKey(key: number?)
	if key == nil then
		return nil
	end
	return dict[key]
end

return getAvatarLookPublishErrorMessageKey