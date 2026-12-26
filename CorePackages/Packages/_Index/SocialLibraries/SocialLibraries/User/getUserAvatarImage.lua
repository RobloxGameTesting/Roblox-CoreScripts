local function getUserAvatarImage(p: string): string
	return string.format("rbxthumb://type=AvatarHeadShot&id=%s&w=150&h=150", tostring(p))
end

return getUserAvatarImage