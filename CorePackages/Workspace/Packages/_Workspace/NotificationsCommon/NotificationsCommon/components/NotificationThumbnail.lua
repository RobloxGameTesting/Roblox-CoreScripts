local Package = script.Parent.Parent
local context = Package.context
local dependencies = require(Package.dependencies)
local React = dependencies.React
local UIBlox = dependencies.UIBlox
local useStyle = UIBlox.Core.Style.useStyle
local LoadableImage = UIBlox.App.Loading.LoadableImage
local kind = require(Package.type)
local getRbxthumbWithTypeSizeAndOptions = dependencies.getRbxthumbWithTypeSizeAndOptions
local UserLibConstants = dependencies.UserLibConstants
local constants = require(Package.constants)
local defineFastFlag = game:DefineFastFlag("EnableStreamAvatarImageUrlThumbnail", false)

local FFlagNotificationThumbnailUseProfileFrameThumbnail = require(Package.Flags.FFlagNotificationThumbnailUseProfileFrameThumbnail)

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local iconslogoblock = Images["icons/logo/block"]
local iconscommonsafety = Images["icons/common/safety"]

local useNotificationCardState = require(context.useNotificationCardState)

local function fn(idType)
	if idType == kind.SENDERThumbnailTypeEnum.Game then
		return UserLibConstants.RbxthumbTypes.GameIcon
	elseif idType == kind.SENDERThumbnailTypeEnum.User then
		return UserLibConstants.RbxthumbTypes.AvatarHeadShot
	elseif idType == kind.SENDERThumbnailTypeEnum.Group then
		return UserLibConstants.RbxthumbTypes.GroupIcon
	elseif idType == kind.SENDERThumbnailTypeEnum.Asset then
		return UserLibConstants.RbxthumbTypes.Asset
	elseif idType == kind.SENDERThumbnailTypeEnum.Bundle then
		return UserLibConstants.RbxthumbTypes.BundleThumbnail
	elseif idType == kind.SENDERThumbnailTypeEnum.GamePass then
		return UserLibConstants.RbxthumbTypes.GamePass
	end
	if defineFastFlag and idType == kind.SENDERThumbnailTypeEnum.AvatarImageUrl then
		return UserLibConstants.RbxthumbTypes.AvatarImageUrl
	end

	return UserLibConstants.RbxthumbTypes.GameIcon
end

local function fn2(p) -- 2 equivalent calls inferred from this helper
	return p.idType == kind.SENDERThumbnailTypeEnum.User
		or defineFastFlag and p.idType == kind.SENDERThumbnailTypeEnum.AvatarImageUrl
end

local function NotificationThumbnail()
	local notificationCardState = useNotificationCardState("thumbnail")
	if notificationCardState == nil or #notificationCardState == 0 then
		return nil
	end
	local entry = notificationCardState[1]
	if entry == nil then
		return nil
	end
	if not defineFastFlag and entry.idType == kind.SENDERThumbnailTypeEnum.AvatarImageUrl then
		return nil
	end
	local style = useStyle()

	if entry.idType == kind.SENDERThumbnailTypeEnum.Icon then
		if entry.id == constants.SafetyThumbnailId then
			return React.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				BorderSizePixel = 0,
			}, {
				Icon = React.createElement(ImageSetLabel, {
					Size = UDim2.fromScale(1, 1),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					LayoutOrder = 1,
					Image = iconscommonsafety,
					BackgroundTransparency = 1,
					ImageColor3 = style.Theme.IconDefault.Color,
				}),
			})
		end

		return React.createElement("Frame", {
			BackgroundTransparency = 0,
			Size = UDim2.fromScale(1, 1),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			BackgroundColor3 = style.Tokens.Color.System.Emphasis.Color3,
			BorderSizePixel = 0,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 11) }),
			Icon = React.createElement(ImageSetLabel, {
				Size = UDim2.fromScale(0.75, 0.75),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				LayoutOrder = 1,
				Image = iconslogoblock,
				BackgroundTransparency = 1,
				ImageColor3 = style.Tokens.Color.Extended.White.White_100.Color3,
			}),
		})
	end

	local image
	if defineFastFlag and fn(entry.idType) == UserLibConstants.RbxthumbTypes.AvatarImageUrl then
		image = entry.id
	elseif FFlagNotificationThumbnailUseProfileFrameThumbnail then
		image = getRbxthumbWithTypeSizeAndOptions(
			entry.id,
			fn(entry.idType),
			150,
			nil,
			nil,
			fn2(entry) -- inferred equivalent call
		)
	else
		image = getRbxthumbWithTypeSizeAndOptions(entry.id, fn(entry.idType), 150)
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		BorderSizePixel = 0,
	}, {
		Thumbnail = React.createElement(LoadableImage, {
			BackgroundTransparency = 0,
			BackgroundColor3 = style.Theme.BackgroundDefault.Color,
			Image = image,
			Size = UDim2.fromScale(1, 1),
			cornerRadius = if fn2(entry) then UDim.new(0.5, 0) else UDim.new(0, 8), -- inferred equivalent call
			showFailedStateWhenLoadingFailed = true,
			useShimmerAnimationWhileLoading = true,
			ZIndex = 1,
		}),
	})
end

return NotificationThumbnail