local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Image = Foundation.Image
local getRbxThumb = Foundation.Utility.getRbxThumb
local ThumbnailType = Foundation.Enums.ThumbnailType
local ThumbnailSize = Foundation.Enums.ThumbnailSize

local function BuildJoinCardMedia(props)
	local isBanner = props.slot == "Banner"
	return React.createElement(Image, {
		Image = if isBanner
			then getRbxThumb(ThumbnailType.Avatar, props.userId, ThumbnailSize.Large)
			else getRbxThumb(ThumbnailType.AvatarHeadShot, props.userId, ThumbnailSize.Medium),
		ScaleType = Enum.ScaleType.Fit,
		tag = { ["size-full"] = true, ["radius-small bg-surface-200"] = not isBanner },
	}, {
		BottomFade = if isBanner
			then React.createElement("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.7, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			})
			else nil,
	})
end

return BuildJoinCardMedia