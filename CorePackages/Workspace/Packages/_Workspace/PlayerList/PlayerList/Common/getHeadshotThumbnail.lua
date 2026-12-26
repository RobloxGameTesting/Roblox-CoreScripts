local function getHeadshotThumbnail(p): string
	return `rbxthumb://type=AvatarHeadShot&id={tostring(p)}&w=150&h=150`
end

return getHeadshotThumbnail