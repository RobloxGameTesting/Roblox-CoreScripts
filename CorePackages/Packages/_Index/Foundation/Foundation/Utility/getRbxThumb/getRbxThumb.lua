local Foundation = script:FindFirstAncestor("Foundation")

local ThumbnailType = require(Foundation.Enums.ThumbnailType)

local ThumbnailSize = require(Foundation.Enums.ThumbnailSize)

local getAssetIdAsNumeric = require(Foundation.Utility.getAssetIdAsNumeric)

local dict = {
	[ThumbnailType.Asset] = {
		[ThumbnailSize.Medium] = Vector2.new(150, 150),
		[ThumbnailSize.Large] = Vector2.new(420, 420),
	},
	[ThumbnailType.Avatar] = {
		[ThumbnailSize.Small] = Vector2.new(48, 48),
		[ThumbnailSize.Medium] = Vector2.new(150, 150),
		[ThumbnailSize.Large] = Vector2.new(420, 420),
		[ThumbnailSize.XLarge] = Vector2.new(720, 720),
	},
	[ThumbnailType.AvatarBust] = {
		[ThumbnailSize.Small] = Vector2.new(50, 50),
		[ThumbnailSize.Medium] = Vector2.new(150, 150),
		[ThumbnailSize.Large] = Vector2.new(420, 420),
	},
	[ThumbnailType.AvatarHeadShot] = {
		[ThumbnailSize.Small] = Vector2.new(48, 48),
		[ThumbnailSize.Medium] = Vector2.new(150, 150),
		[ThumbnailSize.Large] = Vector2.new(420, 420),
	},
	[ThumbnailType.BadgeIcon] = { [ThumbnailSize.Medium] = Vector2.new(150, 150) },
	[ThumbnailType.BundleThumbnail] = {
		[ThumbnailSize.Medium] = Vector2.new(150, 150),
		[ThumbnailSize.Large] = Vector2.new(420, 420),
	},
	[ThumbnailType.FontFamily] = { [ThumbnailSize.Medium] = Vector2.new(1200, 80) },
	[ThumbnailType.GameIcon] = {
		[ThumbnailSize.Small] = Vector2.new(50, 50),
		[ThumbnailSize.Medium] = Vector2.new(150, 150),
	},
	[ThumbnailType.GamePass] = { [ThumbnailSize.Medium] = Vector2.new(150, 150) },
	[ThumbnailType.GameThumbnail] = {
		[ThumbnailSize.Small] = Vector2.new(256, 144),
		[ThumbnailSize.Medium] = Vector2.new(384, 216),
		[ThumbnailSize.Large] = Vector2.new(480, 270),
		[ThumbnailSize.XLarge] = Vector2.new(768, 432),
	},
	[ThumbnailType.GroupIcon] = {
		[ThumbnailSize.Medium] = Vector2.new(150, 150),
		[ThumbnailSize.Large] = Vector2.new(420, 420),
	},
	[ThumbnailType.Outfit] = {
		[ThumbnailSize.Medium] = Vector2.new(150, 150),
		[ThumbnailSize.Large] = Vector2.new(420, 420),
	},
}

local function getRbxThumb(key, p, p2, p3)
	local vector = dict[key][p2 or ThumbnailSize.Medium]

	local assetIdAsNumeric = getAssetIdAsNumeric(p)

	if not vector then
		warn(`Unsupported size {p2} for media type: {key}, defaulting to {ThumbnailSize.Medium}`)
		vector = dict[key][ThumbnailSize.Medium]
	end

	local text = `rbxthumb://type={key}&id={assetIdAsNumeric}&w={vector.X}&h={vector.Y}`

	if key == ThumbnailType.AvatarHeadShot and p3 and p3.includeProfileFrame then
		text ..= "&includeprofileframe=true"
	end

	return text
end

return getRbxThumb