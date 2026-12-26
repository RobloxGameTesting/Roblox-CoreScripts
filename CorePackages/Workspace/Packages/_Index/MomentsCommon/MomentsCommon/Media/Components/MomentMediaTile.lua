local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent
local Foundation = require(parent.Foundation)

local React = require(parent.React)

local MomentMediaView = require(script.Parent.MomentMediaView)
local MediaTypes = require(script.Parent.Parent.MediaTypes)
local useVideoPosterFrame = require(script.Parent.Parent.useVideoPosterFrame)

local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius

local function MomentMediaTile(props)
	local mediaItem = props.mediaItem
	local cornerRadius = mediaItem.cornerRadius
	local isVideo = mediaItem.captureType == Enum.CaptureType.Video
	local content = if isVideo then mediaItem.content else nil
	local videoPosterFrame = useVideoPosterFrame(content)

	local v = if isVideo then videoPosterFrame else mediaItem.posterContent

	if props.isActive and isVideo then
		return React.createElement(MomentMediaView, {
			momentId = mediaItem.momentId,
			posterContent = v,
			cornerRadius = cornerRadius,
			suppressTapToToggle = true,
			holdPosterUntilPlaying = true,
			tag = "size-full clip",
		})
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, {
		Shimmer = React.createElement(Skeleton, {
			radius = if cornerRadius then Radius.Large else Radius.None,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
		}),
		Poster = if v ~= nil
			then React.createElement("ImageLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ImageContent = v,
				ScaleType = Enum.ScaleType.Crop,
				ZIndex = 2,
			}, {
				Corner = if cornerRadius ~= nil
					then React.createElement("UICorner", {
						CornerRadius = UDim.new(0, cornerRadius),
					})
					else nil,
			})
			else nil,
	})
end

return MomentMediaTile